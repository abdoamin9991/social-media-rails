class GroupsController < ApplicationController
  # GET /groups — list all groups
  def index
    @groups = Group.includes(:owner, :members).order(created_at: :desc)
  end

  # GET /groups/:id — show group details and its members
  def show
    @group = Group.includes(:owner, :members).find(params[:id])
  end

  # GET /groups/new — render form to create a new group
  def new
    @group = Group.new
  end

  # POST /groups — create a group, auto-join creator as member
  def create
    @group = current_user.owned_groups.build(group_params)
    if @group.save
      # Owner automatically becomes a member
      @group.members << current_user
      redirect_to @group, notice: "Group created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /groups/:id/edit — only owner can edit
  def edit
    @group = current_user.owned_groups.find(params[:id])
  end

  # PATCH /groups/:id — only owner can update
  def update
    @group = current_user.owned_groups.find(params[:id])
    if @group.update(group_params)
      redirect_to @group, notice: "Group updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /groups/:id — only owner can delete
  def destroy
    @group = current_user.owned_groups.find(params[:id])
    @group.destroy
    redirect_to groups_path, notice: "Group deleted."
  end

  # GET /groups/:id/members — list all members
  def members
    @group = Group.find(params[:id])
    @members = @group.members
  end

  private

  def group_params
    params.require(:group).permit(:title, :description)
  end
end
