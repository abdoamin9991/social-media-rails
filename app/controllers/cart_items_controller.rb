class CartItemsController < ApplicationController
  before_action :set_cart

  def create
    product = Product.find(params[:product_id])
    stock = product.stock.to_i
    if stock < 1
      redirect_back fallback_location: product_path(product), alert: "This product is out of stock."
      return
    end

    item = @cart.cart_items.find_or_initialize_by(product_id: product.id)
    add_qty = (params[:quantity].presence || 1).to_i.clamp(1, stock)

    if item.persisted?
      new_qty = [ item.quantity.to_i + add_qty, stock ].min
      item.update!(quantity: new_qty)
    else
      item.quantity = [ add_qty, stock ].min
      item.save!
    end

    redirect_to cart_path, notice: "Added to cart."
  rescue ActiveRecord::RecordInvalid => e
    redirect_back fallback_location: products_path, alert: e.record.errors.full_messages.to_sentence
  end

  def update
    @item = @cart.cart_items.find(params[:id])
    stock = @item.product.stock.to_i
    qty = cart_item_params[:quantity].to_i

    if qty < 1
      @item.destroy
      redirect_to cart_path, notice: "Removed from cart."
      return
    end

    if qty > stock
      redirect_to cart_path, alert: "Only #{stock} in stock for #{@item.product.name}."
      return
    end

    if @item.update(quantity: qty)
      redirect_to cart_path, notice: "Cart updated."
    else
      redirect_to cart_path, alert: @item.errors.full_messages.to_sentence
    end
  end

  def destroy
    @item = @cart.cart_items.find(params[:id])
    @item.destroy
    redirect_to cart_path, notice: "Removed from cart."
  end

  private

  def set_cart
    @cart = current_cart
  end

  def cart_item_params
    params.require(:cart_item).permit(:quantity)
  end
end
