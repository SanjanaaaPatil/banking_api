class TransactionsController < ApplicationController
  before_action :authenticate_client!
  before_action :authorize_client!

  def create
    sender_account = @current_client.bank_accounts.find_by(id: params[:sender_account_id])
    beneficiary = @current_client.beneficiaries.find_by(id: params[:beneficiary_id], approved: true)

    return render json: { error: "Invalid sender account." }, status: :not_found unless sender_account
    return render json: { error: "Beneficiary not approved." }, status: :unprocessable_entity unless beneficiary

    amount = params[:amount].to_f
    if amount <= 0
      return render json: { error: "Amount must be greater than zero." }, status: :unprocessable_entity
    end

    if sender_account.balance - amount < 2000
      return render json: { error: "Insufficient balance, Minimum balance Rs 2000 must be maintained." }, status: :unprocessable_entity
    end

    transaction = Transaction.new(sender_account: sender_account, beneficiary: beneficiary, amount: amount, status: "Pending")

    if transaction.save
      render json: { message: "Transaction initiated and waiting for the admin approval", transaction_id: transaction.id }, status: :created
    else
      render json: { errors: transaction.errors.full_messages }, status: :unprocessable_entity
    end
  end
  def authorize_client!
    render json: { error: "Access denied" }, status: :forbidden unless @current_client&.role == "client"
  end
end
