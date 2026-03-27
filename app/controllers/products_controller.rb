class ProductsController < ApplicationController
  before_action :require_seller, only: [ :new, :create, :edit, :update, :destroy ]

  def index
    @products = Product.includes(:user).order(created_at: :desc)
  end

  def show
    @product = Product.includes(:user).find(params[:id])
  end

  def new
    @product = current_user.products.build
  end

  def create
    @product = current_user.products.build(product_params)
    if @product.save
      redirect_to @product, notice: "Product created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @product = current_user.products.find(params[:id])
  end

  def update
    @product = current_user.products.find(params[:id])
    if @product.update(product_params)
      redirect_to @product, notice: "Product updated."
    elsif params[:return_to] == "show"
      redirect_to @product, alert: @product.errors.full_messages.to_sentence
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product = current_user.products.find(params[:id])
    @product.destroy
    redirect_to products_path, notice: "Product deleted."
  end

  private

  def product_params
    params.require(:product).permit(:name, :description, :price, :stock, :category, :image)
  end

  def require_seller
    return if current_user.is_seller?

    redirect_to products_path, alert: "Only sellers can manage products. Enable selling in your profile."
  end
end
