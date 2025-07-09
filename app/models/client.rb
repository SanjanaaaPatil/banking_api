class Client < ApplicationRecord
  has_secure_password
  has_many :bank_accounts, dependent: :destroy

  validates :name, :email, presence: true
  EMAIL_REGEX =/\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i
  validates :email, uniqueness: true, format: { with: EMAIL_REGEX }
  validates :role, inclusion: { in: %w[client admin] }

  has_many :beneficiaries
  has_many :notifications
end
