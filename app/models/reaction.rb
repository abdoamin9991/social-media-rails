class Reaction < ApplicationRecord
  belongs_to :user
  belongs_to :reactable, polymorphic: true
  validates :kind, presence: true, inclusion: { in: %w[like dislike love laugh cry] }
end
