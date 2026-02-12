class CreateHocReadings < ActiveRecord::Migration[7.1]
  def change
    create_table :hoc_readings, id: :uuid do |t|
      t.references :hoc_area, null: false, foreign_key: true, type: :uuid
      t.date :reading_date, null: false
      t.decimal :measurement, precision: 5, scale: 3, null: false
      t.text :notes
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :hoc_readings, :deleted_at
    add_index :hoc_readings, :reading_date
    add_index :hoc_readings, [:hoc_area_id, :reading_date]
  end
end
