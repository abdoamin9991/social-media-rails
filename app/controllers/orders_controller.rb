class OrdersController < ApplicationController
  def index
    @orders = current_user.orders.order(created_at: :desc).includes(order_items: :product)
  end

  def show
    @order = current_user.orders.includes(order_items: :product).find(params[:id])
  end

  def new
    @cart = current_cart
    if @cart.cart_items.empty?
      redirect_to cart_path, alert: "Your cart is empty."
      return
    end
    @order = Order.new
  end

  def create
    @cart = current_cart
    if @cart.cart_items.empty?
      redirect_to cart_path, alert: "Your cart is empty."
      return
    end

    @cart.cart_items.each do |ci|
      if ci.product.stock.to_i < ci.quantity.to_i
        redirect_to cart_path, alert: "#{ci.product.name} is no longer available in that quantity."
        return
      end
    end

    total = @cart.cart_items.sum { |ci| ci.product.price.to_d * ci.quantity.to_i }

    @order = current_user.orders.build(
      shipping_address: order_params[:shipping_address],
      total_price: total,
      status: :pending,
      tracking_number: "TRK-#{SecureRandom.hex(6).upcase}"
    )

    ActiveRecord::Base.transaction do
      @order.save!
      @cart.cart_items.each do |ci|
        p = ci.product
        @order.order_items.create!(
          product: p,
          quantity: ci.quantity,
          price_at_purchase: p.price
        )
        p.update!(stock: p.stock.to_i - ci.quantity.to_i)
      end
      @cart.cart_items.destroy_all
    end

    redirect_to @order, notice: "Order placed."
  rescue ActiveRecord::RecordInvalid
    @cart = current_cart
    render :new, status: :unprocessable_entity
  end

  private

  def order_params
    params.require(:order).permit(:shipping_address)
  end
end
