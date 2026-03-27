class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }

  before_validation :normalize_quantity

  def line_total
    product.price.to_d * quantity.to_i
  end

  private

  def normalize_quantity
    q = quantity
    self.quantity = q.blank? ? 1 : [ q.to_i, 1 ].max
  end
end
