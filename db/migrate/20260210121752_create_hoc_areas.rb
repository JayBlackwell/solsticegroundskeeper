class CreateHocAreas < ActiveRecord::Migration[7.1]
  def change
    create_table :hoc_areas, id: :uuid do |t|
      t.string :name, null: false
      t.string :measurement_unit, default: "inches", null: false
      t.integer :sort_order, default: 0, null: false
      t.boolean :is_active, default: true, null: false
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :hoc_areas, :deleted_at
    add_index :hoc_areas, :sort_order
  end
end
