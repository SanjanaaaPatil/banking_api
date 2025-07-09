class BankAccountsController < ApplicationController
    before_action :authenticate_client!
    before_action :authorize_client!

    before_action :set_account, only: [ :transaction, :statements, :show ]

  def create
    account_type = params[:account_type].to_s.downcase
    valid_account_types = %w[savings current fixed bsbda]


    case account_type
    when "savings", "current", "fixed", "bsbda"
      account = @current_client.bank_accounts.new(bank_account_params)

      if account.balance.to_f < 2000
        return render json: { error: "Minimum balance to open an account is ₹2000" }, status: :unprocessable_entity
      end

      if account.save
        render json: account, status: :created
      else
        render json: { errors: account.errors.full_messages }, status: :unprocessable_entity
      end

    else
      render json: { error: "Invalid account type. Allowed bank account types: Savings, Current, Fixed, BSBDA" }, status: :unprocessable_entity
    end
  end

  def index
    accounts = @current_client.bank_accounts
    render json: accounts
  end


  def show
    render json: @account
  end


  def transaction
    amount = params[:amount].to_f
    action = params[:action_type].to_s.downcase
    if amount <= 0
      return render json: { error: "Amount must be greater than 0!" }, status: :unprocessable_entity
    end

    case action
    when "deposit"
      new_balance = nil
      @account.with_lock do
        @account.update!(balance: @account.balance + amount)
        Transaction.create!(sender_account_id: @account.id, amount: amount, transaction_type: "deposit", status: "completed")
        new_balance = @account.balance
      end
    render json: { message: "Deposit successful.", balance: new_balance }, status: :ok


    when "withdraw"
      if @account.balance - amount < 2000
        return render json: { error: "Minimum balance of ₹2000 must be maintained" }, status: :unprocessable_entity
      end

      new_balance = nil
      @account.with_lock do
        @account.update!(balance: @account.balance - amount)
        Transaction.create!(sender_account_id: @account.id, amount: amount, transaction_type: "withdraw", status: "completed")
        new_balance = @account.balance
    end
    render json: { message: "Withdrawal successful", balance: new_balance }, status: :ok
    else
    render json: { error: "Invalid action type. Use deposit or withdraw" }, status: :unprocessable_entity
    end
  end

  def transactions
    account = @current_client.bank_accounts.find_by(id: params[:id])
    return render json: { error: "Account not found" }, status: :not_found unless account

    transactions = account.sent_transactions.includes(:beneficiary)

    render json: transactions.map { |txn|
      {
        id: txn.id, amount: txn.amount, status: txn.status, created_at: txn.created_at, beneficiary_name: txn.beneficiary&.name, beneficiary_account_number: txn.beneficiary&.account_number
      }
    }, status: :ok
  end

  def statements
    transactions = @account.sent_transactions.includes(:beneficiary)
    transactions = transactions.where("created_at >=?", params[:start_date]) if params[:start_date].present?
    transactions = transactions.where("created_at <=?", params[:end_date]) if params[:end_date].present?
    transactions = transactions.where(transaction_type: params[:type]) if params[:type].present?
    transactions = transactions.joins(:beneficiary).where(clients: { id: params[:beneficiary_id] }) if params[:beneficiary_id].present?
    if params[:min_amount].present?
      transactions = transactions.where("amount > ?", params[:min_amount].to_f)
    end

    render json: transactions.map do |txn|
      {
        reference_id: txn.id, amount: txn.amount, transaction_type: txn.transaction_type, status: txn.status, timestamp: txn.created_at, beneficiary: txn.beneficiary&.name,
        beneficiary_account: txn.beneficiary&.account_number
      }
    end
  end

  private

  def set_account
    @account = @current_client.bank_accounts.find_by(id: params[:id])
    unless @account
      render json: { error: "Account not found" }, status: :not_found
    end
  end

  def bank_account_params
    params.permit(:account_number, :account_type, :balance)
  end

  def authorize_client!
    unless @current_client&.role == "client"
      render json: { error: "Only clients can access this resource" }, status: :forbidden
    end
  end
end
