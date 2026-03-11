class PostsController < ApplicationController
  def index
    # Show public posts + posts from groups user is approved member of
    group_ids = current_user.group_memberships.approved.pluck(:group_id)
    @posts = Post.where(group_id: [nil, *group_ids])
                 .includes(:user, :group, comments: [ :user, reactions: :user ], reactions: :user)
                 .order(created_at: :desc)
    @post = Post.new
  end

  def show
    @post = Post.includes(:user, :group, comments: [ :user, reactions: :user ], reactions: :user).find(params[:id])
    # Block access to group posts if not an approved member
    if @post.group.present? && !@post.group.approved_member?(current_user)
      redirect_to root_path, alert: "You don't have access to this post."
    end
  end

  def create
    @post = current_user.posts.build(post_params)
    if @post.save
      redirect_to root_path, notice: "Post created."
    else
      group_ids = current_user.group_memberships.approved.pluck(:group_id)
      @posts = Post.where(group_id: [nil, *group_ids])
                   .includes(:user, :group, comments: [ :user, reactions: :user ], reactions: :user)
                   .order(created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @post = current_user.posts.find(params[:id])
    @post.destroy
    redirect_back fallback_location: root_path, notice: "Post deleted."
  end

  private

  def post_params
    params.require(:post).permit(:body, :image)
  end
end
