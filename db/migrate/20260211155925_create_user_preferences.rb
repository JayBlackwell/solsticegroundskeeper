class CreateUserPreferences < ActiveRecord::Migration[7.1]
  def change
    create_table :user_preferences, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :preference_key, null: false
      t.text :preference_value

      t.timestamps
    end

    add_index :user_preferences, [:user_id, :preference_key], unique: true
  end
end
