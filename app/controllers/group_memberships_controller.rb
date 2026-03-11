class GroupMembershipsController < ApplicationController
  # POST /groups/:group_id/membership — join a group
  def create
    @group = Group.find(params[:group_id])
    @group.members << current_user unless @group.members.include?(current_user)
    redirect_to @group, notice: "Joined group."
  end

  # DELETE /groups/:group_id/membership — leave a group (owner can't leave)
  def destroy
    @group = Group.find(params[:group_id])
    if @group.owner == current_user
      redirect_to @group, alert: "Owner can't leave the group."
    else
      @group.group_memberships.find_by(user: current_user)&.destroy
      redirect_to groups_path, notice: "Left group."
    end
  end
end
