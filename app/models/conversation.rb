class Conversation < ApplicationRecord
  belongs_to :group, optional: true
  scope :direct, -> { where(group_id: nil) }
  scope :group, -> { where.not(group_id: nil) }

  has_many :conversation_participants, dependent: :destroy
  has_many :users, through: :conversation_participants
  has_many :messages, dependent: :destroy
end
