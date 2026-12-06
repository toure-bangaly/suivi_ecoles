class CreateRelances < ActiveRecord::Migration[8.1]
  def change
    create_table :relances do |t|
      t.date :date_prevue
      t.string :raison
      t.string :etat
      t.date :date_faite
      t.references :ecole, null: false, foreign_key: true
      t.references :membre, null: false, foreign_key: true

      t.timestamps
    end
  end
end
