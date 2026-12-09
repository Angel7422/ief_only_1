class AddUserToChildren < ActiveRecord::Migration[8.1]
  def change
    add_reference :children, :user, null: false, foreign_key: true
  end
end
