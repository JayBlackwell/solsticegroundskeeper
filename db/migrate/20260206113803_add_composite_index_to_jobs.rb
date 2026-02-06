# frozen_string_literal: true

class AddCompositeIndexToJobs < ActiveRecord::Migration[7.1]
  def change
    # Composite index for workboard queries (job_date + status + priority)
    add_index :jobs, [ :job_date, :status, :priority ], name: "index_jobs_on_date_status_priority"

    # Composite index for employee assignments
    add_index :jobs, [ :employee_id, :job_date ], name: "index_jobs_on_employee_and_date"

    # Index for deleted_at (soft deletes)
    add_index :jobs, :deleted_at, name: "index_jobs_on_deleted_at"
  end
end
