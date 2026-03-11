class AddProfileToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :avatar, :string
    add_column :users, :bio, :text
    add_column :users, :full_name, :string
    add_column :users, :cover_image, :string
    add_column :users, :gender, :string
    add_column :users, :age, :integer
    add_column :users, :job, :string
  end
end
