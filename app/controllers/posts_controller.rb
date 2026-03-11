class PostsController < ApplicationController
  def index
    @posts = Post.all
  end
  def new
    @post = Post.new
    render :new
  end
  def create
    @post = current_user.posts.build(post_params)
    if @post.save
      redirect_to @post, notice: "Post created successfully."
    else
      render :new
    end
  end
  def show
    @post = Post.find(params[:id])
    render :show
  end
  def edit
    @post = Post.find(params[:id])
    render :edit
  end
  def update
    @post = Post.find(params[:id])
    if @post.update(post_params)
      redirect_to @post, notice: "Post updated successfully."
    else
      render :edit
    end
  end
  def destroy
    @post = Post.find(params[:id])
    @post.destroy
    redirect_to posts_path, notice: "Post deleted successfully."
    render :destroy
  end
  private
  def post_params
    params.require(:post).permit(:body)
  end
end
