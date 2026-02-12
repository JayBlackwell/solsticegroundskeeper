class CreatePinPlacements < ActiveRecord::Migration[7.1]
  def change
    create_table :pin_placements do |t|
      t.references :pin_location, null: false, foreign_key: true
      t.date :placement_date
      t.integer :hole_number
      t.text :notes
      t.datetime :deleted_at

      t.timestamps
    end
  end
end
