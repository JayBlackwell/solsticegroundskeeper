class AddEndDateToJobs < ActiveRecord::Migration[7.1]
  def change
    add_column :jobs, :end_date, :date
  end
end
