class Admin::BankAccountsController < ApplicationController
  def index
    accounts = BankAccount.includes(:client)
    render json: accounts, include: { client: { only: [ :id, :name, :email ] } }
  end

  def show
    account = BankAccount.find_by(id: params[:id])
    if account
      render json: account, include: :client
    else
      render json: { error: "Account not found" }, status: :not_found
    end
  end
end
