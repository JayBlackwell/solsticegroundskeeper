# frozen_string_literal: true

class CreateAllFoundationTables < ActiveRecord::Migration[7.1]
  def change
    # Departments
    create_table :departments, id: :uuid do |t|
      t.string :name, limit: 100, null: false
      t.string :code, limit: 20
      t.text :description
      t.uuid :manager_id
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :departments, :code, unique: true
    add_index :departments, :deleted_at

    # Teams
    create_table :teams, id: :uuid do |t|
      t.uuid :department_id, null: false
      t.string :name, limit: 100, null: false
      t.string :color, limit: 7
      t.text :description
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :teams, :department_id
    add_index :teams, :deleted_at
    add_foreign_key :teams, :departments, on_delete: :cascade

    # Employees
    create_table :employees, id: :uuid do |t|
      t.uuid :user_id
      t.string :employee_number, limit: 50, null: false
      t.string :first_name, limit: 100, null: false
      t.string :last_name, limit: 100, null: false
      t.string :email, limit: 255
      t.string :phone, limit: 20
      t.string :mobile, limit: 20
      t.string :photo_url, limit: 500
      t.date :date_of_birth
      t.date :hire_date
      t.date :termination_date
      t.integer :role, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.decimal :hourly_wage, precision: 10, scale: 2
      t.decimal :salary_annual, precision: 12, scale: 2
      t.string :employment_type, limit: 20
      t.uuid :department_id
      t.uuid :team_id
      t.string :group_color, limit: 7
      t.string :language, limit: 10, default: 'en'
      t.boolean :show_on_display_board, default: true
      t.boolean :mobile_app_access, default: false
      t.boolean :kiosk_access, default: false
      t.string :kiosk_pin, limit: 6
      t.uuid :current_job_id
      t.datetime :clocked_in_at
      t.text :notes
      t.boolean :notes_locked, default: false
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :employees, :user_id
    add_index :employees, :employee_number, unique: true
    add_index :employees, :status
    add_index :employees, :department_id
    add_index :employees, :team_id
    add_index :employees, :deleted_at
    add_foreign_key :employees, :users, on_delete: :nullify
    add_foreign_key :employees, :departments, on_delete: :nullify
    add_foreign_key :employees, :teams, on_delete: :nullify
    add_foreign_key :departments, :employees, column: :manager_id, on_delete: :nullify

    # Time Entries
    create_table :time_entries, id: :uuid do |t|
      t.uuid :employee_id, null: false
      t.uuid :job_id
      t.datetime :clock_in_at, null: false
      t.datetime :clock_out_at
      t.integer :duration_minutes
      t.integer :break_minutes, default: 0
      t.boolean :lunch_deducted, default: false
      t.string :entry_method, limit: 20
      t.decimal :clock_in_latitude, precision: 10, scale: 6
      t.decimal :clock_in_longitude, precision: 10, scale: 6
      t.decimal :clock_out_latitude, precision: 10, scale: 6
      t.decimal :clock_out_longitude, precision: 10, scale: 6
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :time_entries, :employee_id
    add_index :time_entries, :job_id
    add_index :time_entries, :clock_in_at
    add_foreign_key :time_entries, :employees, on_delete: :cascade

    # Task Groups
    create_table :task_groups, id: :uuid do |t|
      t.string :name, limit: 100, null: false
      t.text :description
      t.string :color, limit: 7
      t.integer :sort_order, default: 0
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :task_groups, :deleted_at

    # Tasks
    create_table :tasks, id: :uuid do |t|
      t.string :name, limit: 200, null: false
      t.string :short_name, limit: 50
      t.text :description
      t.uuid :task_group_id
      t.string :subgroup, limit: 100
      t.decimal :estimated_hours, precision: 5, scale: 2
      t.boolean :is_recurring, default: false
      t.string :recurrence_pattern, limit: 50
      t.string :color, limit: 7
      t.integer :sort_order, default: 0
      t.boolean :is_favorite, default: false
      t.boolean :is_active, default: true
      t.boolean :is_seasonal, default: false
      t.integer :season_start_month
      t.integer :season_end_month
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :tasks, :task_group_id
    add_index :tasks, :is_active
    add_foreign_key :tasks, :task_groups, on_delete: :nullify

    # Jobs
    create_table :jobs, id: :uuid do |t|
      t.uuid :task_id, null: false
      t.date :job_date, null: false
      t.uuid :employee_id
      t.uuid :assigned_by_id
      t.datetime :assigned_at
      t.decimal :estimated_hours, precision: 5, scale: 2
      t.decimal :actual_hours, precision: 5, scale: 2
      t.integer :sequence_order, default: 0
      t.integer :priority, default: 1
      t.string :status, limit: 20, default: 'pending'
      t.datetime :completed_at
      t.text :notes
      t.text :special_instructions
      t.boolean :exclude_from_overtime, default: false
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :jobs, :task_id
    add_index :jobs, :job_date
    add_index :jobs, :employee_id
    add_index :jobs, :status
    add_foreign_key :jobs, :tasks, on_delete: :restrict
    add_foreign_key :jobs, :employees, on_delete: :nullify
    add_foreign_key :jobs, :users, column: :assigned_by_id, on_delete: :nullify
    add_foreign_key :time_entries, :jobs, on_delete: :nullify

    # Equipment Categories
    create_table :equipment_categories, id: :uuid do |t|
      t.string :name, limit: 100, null: false
      t.text :description
      t.string :color, limit: 7
      t.integer :sort_order, default: 0
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :equipment_categories, :name, unique: true

    # Equipment
    create_table :equipment, id: :uuid do |t|
      t.string :name, limit: 200, null: false
      t.string :equipment_number, limit: 50, null: false
      t.string :nickname, limit: 100
      t.uuid :equipment_category_id
      t.string :manufacturer, limit: 100
      t.string :model, limit: 100
      t.integer :year
      t.string :serial_number, limit: 100
      t.decimal :current_hours, precision: 10, scale: 2, default: 0
      t.decimal :starting_hours, precision: 10, scale: 2, default: 0
      t.boolean :track_hours, default: true
      t.string :fuel_type, limit: 20
      t.decimal :fuel_capacity_gallons, precision: 6, scale: 2
      t.decimal :height_of_cut, precision: 5, scale: 3
      t.string :hoc_unit, limit: 10, default: 'inches'
      t.date :last_service_date
      t.date :next_service_due_date
      t.decimal :service_interval_hours, precision: 8, scale: 2
      t.string :maintenance_status, limit: 20, default: 'good'
      t.string :color, limit: 7
      t.integer :sort_order, default: 0
      t.integer :status, default: 0, null: false
      t.string :photo_url, limit: 500
      t.boolean :is_favorite, default: false
      t.boolean :show_on_display_board, default: true
      t.boolean :is_active, default: true
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :equipment, :equipment_number, unique: true
    add_index :equipment, :equipment_category_id
    add_index :equipment, :status
    add_index :equipment, :maintenance_status
    add_index :equipment, :deleted_at
    add_foreign_key :equipment, :equipment_categories, on_delete: :nullify

    # Work Orders
    create_table :work_orders, id: :uuid do |t|
      t.uuid :equipment_id, null: false
      t.string :work_order_number, limit: 50, null: false
      t.string :title, limit: 200, null: false
      t.text :description
      t.uuid :assigned_to_id
      t.uuid :created_by_id
      t.date :due_date
      t.integer :priority, default: 2
      t.decimal :estimated_hours, precision: 5, scale: 2
      t.decimal :actual_hours, precision: 5, scale: 2
      t.string :status, limit: 20, default: 'open'
      t.datetime :started_at
      t.datetime :completed_at
      t.string :work_order_type, limit: 30, default: 'repair'
      t.decimal :labor_cost, precision: 10, scale: 2
      t.decimal :parts_cost, precision: 10, scale: 2
      t.decimal :total_cost, precision: 10, scale: 2
      t.decimal :equipment_hours_at_completion, precision: 10, scale: 2
      t.boolean :is_scheduled_maintenance, default: false
      t.text :completion_notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :work_orders, :equipment_id
    add_index :work_orders, :work_order_number, unique: true
    add_index :work_orders, :assigned_to_id
    add_index :work_orders, :due_date
    add_index :work_orders, :status
    add_index :work_orders, :deleted_at
    add_foreign_key :work_orders, :equipment, on_delete: :restrict
    add_foreign_key :work_orders, :employees, column: :assigned_to_id, on_delete: :nullify
    add_foreign_key :work_orders, :users, column: :created_by_id, on_delete: :nullify

    # Continue in next message due to length...
  end
end
