class Admin::TransactionsController < ApplicationController
  before_action :authenticate_admin!
  before_action :set_transaction, only: [ :update ]

  def index
    pending_transactions = Transaction.where(status: "pending").includes(:sender_account, beneficiary: :bank_account)

    render json: pending_transactions.as_json(
      only: [ :id, :amount, :status, :created_at ],
      include: {
        sender_account: { only: [ :id, :account_number ] },
        beneficiary: {
          only: [ :id, :name, :account_number ],
          include: {
            bank_account: { only: [ :id, :account_number ] }
          }
        }
      }
    )
  end

  def update
    case params[:status]
    when "approved"
      approve_transaction
    when "rejected"
      reject_transaction
    else
      render json: { error: "Invalid status, Only approved or rejected are allowed." }, status: :unprocessable_entity
    end
  end

  private

  def set_transaction
    @transaction = Transaction.find_by(id: params[:id])
    render json: { error: "Transaction not found." }, status: :not_found unless @transaction
  end

  def approve_transaction
    return render json: { error: "Transaction already processed." }, status: :unprocessable_entity unless @transaction.status == "pending"

    sender = @transaction.sender_account
    receiver = @transaction.beneficiary.bank_account
    amount = @transaction.amount

    if sender.balance < amount
      render json: { error: "Insufficient balance." }, status: :unprocessable_entity
    else
      ActiveRecord::Base.transaction do
        sender.update!(balance: sender.balance - amount)
        receiver.update!(balance: receiver.balance + amount)
        @transaction.update!(status: "approved")
      if sender.balance < 2000
        Notification.create!(
          client: sender.client,
          message: "Alert: Your account balance is below Rs 2000, Minimum balance of Rs 2000 must be maintained!",
          read: false
          )
      end
    end
      render json: { message: "Transaction approved and your funds have been transferred." }
    end
  end

  def announce_downtime
    start_time=params[:start_time]
    end_time=params[:end_time]
    message="Banking services will not be available from #{start_time} to #{end_time} We request you to cooperate, and apologies for the inconvenience caused."
    Client.where(role: "client").find_each do |client|
      Notification.create!(client: client, message: message, read: false)
    end
    render json: { message: "Downtime message sent to all the clients." }, status: :ok
  end

  def reject_transaction
    return render json: { error: "Already Processed." }, status: :unprocessable_entity unless @transaction.status == "pending"

    @transaction.update!(status: "rejected")
    render json: { message: "Transaction has been rejected." }
  end
end
