class Group < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :group_memberships, dependent: :destroy
  has_many :members, through: :group_memberships, source: :user
  has_many :posts, dependent: :destroy

  # Only approved memberships count as actual members
  has_many :approved_memberships, -> { where(status: "approved") }, class_name: "GroupMembership"
  has_many :approved_members, through: :approved_memberships, source: :user

  has_many :pending_memberships, -> { where(status: "pending") }, class_name: "GroupMembership"
  has_many :pending_members, through: :pending_memberships, source: :user

  validates :title, presence: true
  has_one :conversation, dependent: :destroy

  def approved_member?(user)
    approved_memberships.exists?(user: user)
  end

  def pending_member?(user)
    pending_memberships.exists?(user: user)
  end
end
