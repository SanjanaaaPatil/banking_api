class ApplicationController < ActionController::API
  before_action :authorize_request

  private

  def authorize_request
    token = request.headers["Authorization"]&.split&.last
    return render json: { error: "Unauthorized" }, status: :unauthorized unless token

    begin
      decoded = JWT.decode(token, Rails.application.secret_key_base)[0]
      @current_client = Client.find(decoded["client_id"])
    rescue
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def authorize_client!
    render json: { error: "Clients only" }, status: :forbidden unless @current_client&.role == "client"
  end


  def authenticate_client!
    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_client
  end

  def authenticate_admin!
    unless @current_client && @current_client.role == "admin"
    render json: { error: "Unauthorized (admin required)" }, status: :unauthorized
    end
  end


  def authorize_admin!
    render json: { error: "Admins only" }, status: :forbidden unless @current_client&.role == "admin"
  end
end
