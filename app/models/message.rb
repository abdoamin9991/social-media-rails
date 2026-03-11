class Message < ApplicationRecord
  belongs_to :sender, class_name: "User"
  belongs_to :conversation
  validates :body, presence: true, length: { maximum: 280 }
end
