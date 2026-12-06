class CreateContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :contacts do |t|
      t.string :nom
      t.string :prenom
      t.string :tel
      t.string :fonction
      t.references :ecole, null: false, foreign_key: true
      t.references :membre, null: false, foreign_key: true

      t.timestamps
    end
  end
end
