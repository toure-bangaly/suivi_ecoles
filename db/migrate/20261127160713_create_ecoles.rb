class CreateEcoles < ActiveRecord::Migration[8.1]
  def change
    create_table :ecoles do |t|
      t.string :nom
      t.string :ville
      t.string :etape
      t.text :motif_perte
      t.references :membre, null: true, foreign_key: true

      t.timestamps
    end
  end
end
