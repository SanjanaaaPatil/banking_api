class Admin::ClientsController < ApplicationController
  def index
    clients = Client.where(role: "client")
    render json: clients
  end

  def show
    client = Client.find_by(id: params[:id], role: "client")
    if client
      render json: client, include: :bank_accounts
    else
      render json: { error: "Client not found" }, status: :not_found
    end
  end

  def destroy
    client = Client.find_by(id: params[:id], role: "client")
    if client&.destroy
      render json: { message: "Client deleted" }
    else
      render json: { error: "Delete operation failed" }, status: :unprocessable_entity
    end
  end
end
