class CreateMembres < ActiveRecord::Migration[8.1]
  def change
    create_table :membres do |t|
      t.string :nom
      t.string :prenom
      t.string :role
      t.string :num

      t.timestamps
    end
  end
end
