class AuthController < ApplicationController
  skip_before_action :authorize_request, only: [ :login_client, :login_admin ]
  def login_client
    client = Client.find_by(email: params[:email])
    if client&.authenticate(params[:password])&& client.role == "client"
      token = encode_token({ client_id: client.id, role: client.role })
      render json: { token: token, message: "Client login successful" }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end


  def login_admin
    admin = Client.find_by(email: params[:email])
    if admin&.authenticate(params[:password])&& admin.role == "admin"
      token = encode_token({ client_id: admin.id, role: admin.role })
      render json: { token: token, message: "Admin  login successful" }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  private
  def encode_token(payload)
    JWT.encode(payload, Rails.application.credentials.secret_key_base)
  end
end
