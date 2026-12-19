class ChangeDateToDatetimeInEchanges < ActiveRecord::Migration[8.1]
  def change
    change_column :echanges, :date, :datetime
  end
end
