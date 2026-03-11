class Post < ApplicationRecord
  belongs_to :user
  has_one_attached :image
  has_many :comments, dependent: :destroy
  has_many :reactions, as: :reactable, dependent: :destroy
  validates :body, presence: true, length: { maximum: 280 }
end
