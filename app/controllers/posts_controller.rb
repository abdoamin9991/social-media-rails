class PostsController < ApplicationController
  def index
    @posts = Post.includes(:user, comments: [ :user, reactions: :user ], reactions: :user).order(created_at: :desc)
    @post = Post.new
  end

  def show
    @post = Post.includes(:user, comments: [ :user, reactions: :user ], reactions: :user).find(params[:id])
  end

  def create
    @post = current_user.posts.build(post_params)
    if @post.save
      redirect_to root_path, notice: "Post created."
    else
      @posts = Post.includes(:user, comments: [ :user, reactions: :user ], reactions: :user).order(created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @post = current_user.posts.find(params[:id])
    @post.destroy
    redirect_to root_path, notice: "Post deleted."
  end

  private

  def post_params
    params.require(:post).permit(:body, :image)
  end
end
