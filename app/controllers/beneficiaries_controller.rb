class BeneficiariesController < ApplicationController
  before_action :authenticate_client!
  before_action :authorize_client!
  before_action :set_beneficiary, only: [ :approve ]

  # all beneficiaries for the current client
  def index
    beneficiaries = @current_client.beneficiaries.includes(:bank_account)
    render json: beneficiaries.as_json(include: :bank_account), status: :ok
  end

  # Add new beneficiary
  def create
    beneficiary = @current_client.beneficiaries.new(beneficiary_params)
    if beneficiary.save
      render json: { message: "Beneficiary added successfully, Waiting for approval." }, status: :created
    else
      render json: { errors: beneficiary.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # Approve the added beneficiary
  def approve
    if @beneficiary.update(approved: true)
      render json: { message: "Beneficiary has been approved." }, status: :ok
    else
      render json: { errors: @beneficiary.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def beneficiary_params
    params.permit(:name, :account_number, :bank_account_id)
  end


  def set_beneficiary
    @beneficiary = @current_client.beneficiaries.find_by(id: params[:id])
    render json: { error: "Beneficiary not found" }, status: :not_found unless @beneficiary
  end

  def authorize_client!
    render json: { error: "Access denied" }, status: :forbidden unless @current_client&.role == "client"
  end
end
