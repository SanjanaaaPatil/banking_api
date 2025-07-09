class NotificationsController < ApplicationController
  before_action :authenticate_client!
  before_action :authorize_client!
  before_action :set_notification, only: [ :mark_as_read ]

  def index
    notifications = @current_client.notifications.order(created_at: :desc)
    render json: notifications, status: :ok
  end

  def mark_as_read
    if @notification.update(read: true)
      render json: { message: "Notification has been marked as read." }, status: :ok
    else
      render json: { error: "Failed to update the notification." }, status: :unprocessable_entity
    end
  end

  private

  def set_notification
    @notification = @current_client.notifications.find_by(id: params[:id])
    unless @notification
      render json: { error: "Notification not found" }, status: :not_found
    end
  end

  def authorize_client!
    render json: { error: "Access denied" }, status: :forbidden unless @current_client&.role == "client"
  end
end
