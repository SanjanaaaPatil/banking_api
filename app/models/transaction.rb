class Transaction < ApplicationRecord
  belongs_to :sender_account, class_name: "BankAccount"
  belongs_to :beneficiary

  validates :amount, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[pending approved rejected] }
end
