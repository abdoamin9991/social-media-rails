class FollowsController < ApplicationController
  def create
    @user = User.find(params[:profile_id])
    current_user.follow(@user)
    redirect_back fallback_location: profile_path(@user)
  end

  def destroy
    @user = User.find(params[:profile_id])
    current_user.unfollow(@user)
    redirect_back fallback_location: profile_path(@user)
  end
end
