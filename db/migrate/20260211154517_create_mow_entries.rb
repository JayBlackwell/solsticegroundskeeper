class CreateMowEntries < ActiveRecord::Migration[7.1]
  def change
    create_table :mow_entries, id: :uuid do |t|
      t.references :mow_pattern, null: false, foreign_key: true, type: :uuid
      t.date :mow_date, null: false
      t.string :direction, null: false
      t.text :notes
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :mow_entries, :deleted_at
    add_index :mow_entries, :mow_date
    add_index :mow_entries, [:mow_pattern_id, :mow_date]
  end
end
