class CreateMowPatterns < ActiveRecord::Migration[7.1]
  def change
    create_table :mow_patterns, id: :uuid do |t|
      t.string :name, null: false
      t.text :description
      t.string :area_type
      t.boolean :is_active, default: true, null: false
      t.integer :sort_order, default: 0, null: false
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :mow_patterns, :deleted_at
    add_index :mow_patterns, :area_type
    add_index :mow_patterns, :sort_order
  end
end
