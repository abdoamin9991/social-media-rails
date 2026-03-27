class ProfilesController < ApplicationController
  def show
    @user = User.find(params[:id])
    @posts = @user.posts.includes(:comments, reactions: :user).order(created_at: :desc)
  end

  def followers
    @user = User.find(params[:id])
    @users = @user.followers
  end

  def following
    @user = User.find(params[:id])
    @users = @user.following
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if @user.update(profile_params)
      redirect_to profile_path(@user), notice: "Profile updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:full_name, :bio, :gender, :age, :job, :avatar, :cover_image, :is_seller)
  end
end
