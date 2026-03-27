class Product < ApplicationRecord
  belongs_to :user
  has_one_attached :image
  validates :name, presence: true, length: { maximum: 255 }
  validates :description, presence: true, length: { maximum: 1000 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :category, presence: true, length: { maximum: 255 }


  has_many :order_items, dependent: :destroy
  has_many :orders, through: :order_items

  has_many :cart_items, dependent: :destroy
  has_many :carts, through: :cart_items
end
