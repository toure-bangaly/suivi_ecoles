class AddInscriteLeToEcoles < ActiveRecord::Migration[8.1]
  def change
    add_column :ecoles, :inscrite_le, :date
  end
end
