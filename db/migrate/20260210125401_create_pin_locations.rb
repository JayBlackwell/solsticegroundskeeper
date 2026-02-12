class CreatePinLocations < ActiveRecord::Migration[7.1]
  def change
    create_table :pin_locations do |t|
      t.string :name
      t.datetime :deleted_at

      t.timestamps
    end
  end
end
