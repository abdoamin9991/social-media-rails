class ApplicationController < ActionController::Base
  include Authentication

  allow_browser versions: :modern
  before_action :authenticate_user!

  helper_method :current_cart

  def current_cart
    @current_cart ||= current_user.carts.first_or_create!
  end
end
