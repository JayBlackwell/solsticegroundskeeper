class FixGddIndexForReal < ActiveRecord::Migration[7.1]
  def up
    # Remove the old unique index on just gdd_date
    remove_index :growing_degree_days, name: "index_growing_degree_days_on_gdd_date"

    # Add a composite unique index on gdd_date and base_temperature_f
    add_index :growing_degree_days, [ :gdd_date, :base_temperature_f ],
              unique: true,
              name: "index_gdd_on_date_and_base_temp"
  end

  def down
    # Restore the old index
    remove_index :growing_degree_days, name: "index_gdd_on_date_and_base_temp"
    add_index :growing_degree_days, :gdd_date, unique: true
  end
end
