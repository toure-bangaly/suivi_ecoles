class AddFieldsToEcoles < ActiveRecord::Migration[8.1]
  def change
    add_column :ecoles, :statut, :string
    add_column :ecoles, :type_ecole, :string
    add_column :ecoles, :cycle, :string
    add_column :ecoles, :drena, :string
    add_column :ecoles, :nombre_classes, :integer
    add_column :ecoles, :nombre_enseignants, :integer
  end
end
