class ClientsController < ApplicationController
  before_action :authenticate_client!, only: [ :register_admin ]
  before_action :authorize_admin!, only: [ :register_admin ]

  skip_before_action :authorize_request, only: [ :register_client ]

  def register_client
    client=Client.new(client_params)
    client.role="client"
    if client.save
      render json: client_response(client), status: :created
    else
      render json: { errors: client.errors.full_messages }, status: :unprocessable_entity
    end
  end


  def register_admin
    admin=Client.new(client_params)
    admin.role="admin"
    if admin.save
      render json: client_response(admin), status: :created
    else
      render json: { errors: admin.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private
  def client_params
    params.permit(:name, :email, :password, :password_confirmation)
  end

  def client_response(client)
    {
      id: client.id,
      name: client.name,
      email: client.email,
      role: client.role
    }
  end
end
