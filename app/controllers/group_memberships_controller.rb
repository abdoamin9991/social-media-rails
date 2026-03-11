class GroupMembershipsController < ApplicationController
  # POST /groups/:group_id/membership — request to join (pending)
  def create
    @group = Group.find(params[:group_id])
    unless @group.group_memberships.exists?(user: current_user)
      @group.group_memberships.create(user: current_user, status: "pending")
    end
    redirect_to @group, notice: "Join request sent."
  end

  # DELETE /groups/:group_id/membership — leave group (owner can't leave)
  def destroy
    @group = Group.find(params[:group_id])
    if @group.owner == current_user
      redirect_to @group, alert: "Owner can't leave the group."
    else
      @group.group_memberships.find_by(user: current_user)&.destroy
      redirect_to groups_path, notice: "Left group."
    end
  end

  # PATCH /groups/:group_id/memberships/:id/approve — owner approves request
  def approve
    @group = current_user.owned_groups.find(params[:group_id])
    membership = @group.group_memberships.find(params[:id])
    membership.update(status: "approved")
    redirect_to pending_group_path(@group), notice: "#{membership.user.username} approved."
  end

  # DELETE /groups/:group_id/memberships/:id/reject — owner rejects request
  def reject
    @group = current_user.owned_groups.find(params[:group_id])
    membership = @group.group_memberships.find(params[:id])
    membership.destroy
    redirect_to pending_group_path(@group), notice: "Request rejected."
  end

  # DELETE /groups/:group_id/memberships/:id/remove — owner removes a member
  def remove
    @group = current_user.owned_groups.find(params[:group_id])
    membership = @group.group_memberships.find(params[:id])
    if membership.user == @group.owner
      redirect_to members_group_path(@group), alert: "Can't remove the owner."
    else
      membership.destroy
      redirect_to members_group_path(@group), notice: "#{membership.user.username} removed."
    end
  end
end
