class Notification < ApplicationRecord
  belongs_to :client
  validates :message, presence: true
end
