class Beneficiary < ApplicationRecord
  belongs_to :client
  belongs_to :bank_account

  validates :name, presence: true
  validates :account_number, presence: true
  validates :bank_account_id, uniqueness: { scope: :client_id, message: "is already added as beneficiary" }

  has_many :transactions
end
