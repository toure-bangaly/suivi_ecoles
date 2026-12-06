class CreateEchanges < ActiveRecord::Migration[8.1]
  def change
    create_table :echanges do |t|
      t.string :type_echan
      t.text :note
      t.string :nom_interlocuteur
      t.string :resultat
      t.date :date
      t.string :prochaine_etape
      t.references :ecole, null: false, foreign_key: true
      t.references :membre, null: false, foreign_key: true

      t.timestamps
    end
  end
end
