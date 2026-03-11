class AddStatusToGroupMemberships < ActiveRecord::Migration[7.2]
  def change
    add_column :group_memberships, :status, :string, default: "pending", null: false
  end
end
