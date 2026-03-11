class GroupMembership < ApplicationRecord
  belongs_to :group
  belongs_to :user

  validates :user_id, uniqueness: { scope: :group_id }
  validates :status, inclusion: { in: %w[pending approved] }

  scope :pending, -> { where(status: "pending") }
  scope :approved, -> { where(status: "approved") }
end
