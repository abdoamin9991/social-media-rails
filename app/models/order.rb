class Order < ApplicationRecord
  belongs_to :user
  enum :status, { pending: 0, shipped: 1, delivered: 2, cancelled: 3 }
  validates :total_price, presence: true, numericality: { greater_than: 0 }
  validates :shipping_address, presence: true
  validates :tracking_number, presence: true

  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items
end
