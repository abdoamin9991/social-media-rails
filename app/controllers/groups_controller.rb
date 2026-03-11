class GroupsController < ApplicationController
  def index
    @groups = Group.includes(:owner, :approved_members).order(created_at: :desc)
  end

  def show
    @group = Group.find(params[:id])
    @posts = @group.posts.includes(:user, comments: [ :user, reactions: :user ], reactions: :user).order(created_at: :desc)
    @post = Post.new
  end

  def new
    @group = Group.new
  end

  def create
    @group = current_user.owned_groups.build(group_params)
    if @group.save
      # Owner auto-approved
      @group.group_memberships.create(user: current_user, status: "approved")
      redirect_to @group, notice: "Group created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @group = current_user.owned_groups.find(params[:id])
  end

  def update
    @group = current_user.owned_groups.find(params[:id])
    if @group.update(group_params)
      redirect_to @group, notice: "Group updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @group = current_user.owned_groups.find(params[:id])
    @group.destroy
    redirect_to groups_path, notice: "Group deleted."
  end

  def members
    @group = Group.find(params[:id])
    @members = @group.approved_members
  end

  # POST /groups/:id/posts — create a post in a group (approved members only)
  def create_post
    @group = Group.find(params[:id])
    unless @group.approved_member?(current_user)
      redirect_to @group, alert: "You must be an approved member to post."
      return
    end
    @post = current_user.posts.build(post_params)
    @post.group = @group
    if @post.save
      redirect_to @group, notice: "Post created."
    else
      @posts = @group.posts.includes(:user, comments: [ :user, reactions: :user ], reactions: :user).order(created_at: :desc)
      render :show, status: :unprocessable_entity
    end
  end

  # GET /groups/:id/pending — owner sees pending join requests
  def pending
    @group = current_user.owned_groups.find(params[:id])
    @pending = @group.pending_members
  end

  private

  def group_params
    params.require(:group).permit(:title, :description)
  end

  def post_params
    params.require(:post).permit(:body, :image)
  end
end
