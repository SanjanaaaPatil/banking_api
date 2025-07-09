class BankAccount < ApplicationRecord
  belongs_to :client
  validates :account_number, presence: true, uniqueness: true
  validates :account_type, presence: true
  validates :balance, numericality: { greater_than_or_equal_to: 2000, message: "Minimum balance while opening the account should be Rs 2000" }, on: :create

  has_many :beneficiaries
  has_many :sent_transactions, class_name: "Transaction", foreign_key: "sender_account_id"
end
