class Comment < ApplicationRecord
  belongs_to :post
  has_one_attached :image
  belongs_to :user
  has_many :reactions, as: :reactable, dependent: :destroy
end
