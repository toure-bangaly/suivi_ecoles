class AddPasswordDigestToMembres < ActiveRecord::Migration[8.1]
  def change
    add_column :membres, :password_digest, :string
    add_index :membres, :num, unique: true
  end
end
