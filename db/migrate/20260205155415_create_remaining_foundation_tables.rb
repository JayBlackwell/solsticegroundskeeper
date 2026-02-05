# frozen_string_literal: true

class CreateRemainingFoundationTables < ActiveRecord::Migration[7.1]
  def change
    # Inventory Items
    create_table :inventory_items, id: :uuid do |t|
      t.string :name, limit: 200, null: false
      t.string :part_number, limit: 100
      t.string :sku, limit: 50
      t.text :description
      t.string :category, limit: 100
      t.string :supplier_name, limit: 200
      t.string :supplier_part_number, limit: 100
      t.integer :quantity_on_hand, default: 0, null: false
      t.integer :reorder_point, default: 0
      t.integer :reorder_quantity, default: 1
      t.decimal :unit_cost, precision: 10, scale: 2
      t.string :cost_currency, limit: 3, default: 'USD'
      t.string :location, limit: 100
      t.string :photo_url, limit: 500
      t.boolean :is_active, default: true
      t.boolean :low_stock_alert, default: false
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :inventory_items, :part_number
    add_index :inventory_items, :quantity_on_hand

    # Work Order Parts
    create_table :work_order_parts, id: :uuid do |t|
      t.uuid :work_order_id, null: false
      t.uuid :inventory_item_id
      t.string :part_name, limit: 200, null: false
      t.string :part_number, limit: 100
      t.integer :quantity, default: 1, null: false
      t.decimal :unit_cost, precision: 10, scale: 2
      t.decimal :total_cost, precision: 10, scale: 2
      t.text :notes
      t.timestamps
    end
    add_index :work_order_parts, :work_order_id
    add_index :work_order_parts, :inventory_item_id
    add_foreign_key :work_order_parts, :work_orders, on_delete: :cascade
    add_foreign_key :work_order_parts, :inventory_items, on_delete: :nullify

    # Equipment Hour Readings
    create_table :equipment_hour_readings, id: :uuid do |t|
      t.uuid :equipment_id, null: false
      t.uuid :recorded_by_id
      t.decimal :hour_reading, precision: 10, scale: 2, null: false
      t.datetime :reading_date, null: false
      t.string :source, limit: 20, default: 'manual'
      t.text :notes
      t.timestamps
    end
    add_index :equipment_hour_readings, :equipment_id
    add_index :equipment_hour_readings, :reading_date
    add_index :equipment_hour_readings, [ :equipment_id, :reading_date ]
    add_foreign_key :equipment_hour_readings, :equipment, on_delete: :cascade
    add_foreign_key :equipment_hour_readings, :users, column: :recorded_by_id, on_delete: :nullify

    # Fuel Entries
    create_table :fuel_entries, id: :uuid do |t|
      t.uuid :equipment_id, null: false
      t.uuid :recorded_by_id
      t.decimal :gallons, precision: 8, scale: 2, null: false
      t.decimal :cost_per_gallon, precision: 6, scale: 3
      t.decimal :total_cost, precision: 10, scale: 2
      t.decimal :equipment_hours, precision: 10, scale: 2
      t.datetime :fill_date, null: false, default: -> { 'CURRENT_TIMESTAMP' }
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :fuel_entries, :equipment_id
    add_index :fuel_entries, :fill_date
    add_index :fuel_entries, [ :equipment_id, :fill_date ]
    add_foreign_key :fuel_entries, :equipment, on_delete: :cascade
    add_foreign_key :fuel_entries, :users, column: :recorded_by_id, on_delete: :nullify

    # Safety Cards
    create_table :safety_cards, id: :uuid do |t|
      t.string :title, limit: 200, null: false
      t.text :description
      t.date :card_date, null: false
      t.string :status, limit: 20, default: 'draft'
      t.integer :total_items, default: 0
      t.integer :completed_items, default: 0
      t.boolean :is_completed, default: false
      t.datetime :completed_at
      t.uuid :created_by_id
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :safety_cards, :card_date
    add_index :safety_cards, :is_completed
    add_foreign_key :safety_cards, :users, column: :created_by_id, on_delete: :nullify

    # Safety Card Items
    create_table :safety_card_items, id: :uuid do |t|
      t.uuid :safety_card_id, null: false
      t.string :item_text, limit: 500, null: false
      t.integer :sequence_order, default: 0
      t.boolean :is_checked, default: false
      t.uuid :checked_by_id
      t.datetime :checked_at
      t.timestamps
    end
    add_index :safety_card_items, :safety_card_id
    add_foreign_key :safety_card_items, :safety_cards, on_delete: :cascade
    add_foreign_key :safety_card_items, :users, column: :checked_by_id, on_delete: :nullify

    # Safety Card Signatures
    create_table :safety_card_signatures, id: :uuid do |t|
      t.uuid :safety_card_id, null: false
      t.uuid :employee_id, null: false
      t.string :signature_data, limit: 5000
      t.datetime :signed_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }
      t.timestamps
    end
    add_index :safety_card_signatures, :safety_card_id
    add_index :safety_card_signatures, :employee_id
    add_index :safety_card_signatures, [ :safety_card_id, :employee_id ], unique: true
    add_foreign_key :safety_card_signatures, :safety_cards, on_delete: :cascade
    add_foreign_key :safety_card_signatures, :employees, on_delete: :cascade

    # Certifications
    create_table :certifications, id: :uuid do |t|
      t.string :name, limit: 200, null: false
      t.text :description
      t.string :certification_type, limit: 50
      t.integer :validity_period_days
      t.boolean :requires_renewal, default: true
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :certifications, :name, unique: true

    # Employee Certifications
    create_table :employee_certifications, id: :uuid do |t|
      t.uuid :employee_id, null: false
      t.uuid :certification_id, null: false
      t.date :issue_date, null: false
      t.date :expiration_date
      t.string :certification_number, limit: 100
      t.string :status, limit: 20, default: 'active'
      t.boolean :is_expired, default: false
      t.string :document_url, limit: 500
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :employee_certifications, :employee_id
    add_index :employee_certifications, :certification_id
    add_index :employee_certifications, :status
    add_index :employee_certifications, [ :employee_id, :certification_id ]
    add_foreign_key :employee_certifications, :employees, on_delete: :cascade
    add_foreign_key :employee_certifications, :certifications, on_delete: :cascade

    # Applications (Fertilizer/Pesticide)
    create_table :applications, id: :uuid do |t|
      t.date :application_date, null: false
      t.string :application_type, limit: 30, null: false
      t.string :area_name, limit: 200
      t.decimal :area_size, precision: 10, scale: 2
      t.string :area_unit, limit: 20, default: 'sqft'
      t.decimal :temperature_f, precision: 5, scale: 2
      t.integer :wind_speed_mph
      t.string :wind_direction, limit: 10
      t.integer :humidity_percent
      t.uuid :applied_by_id
      t.uuid :recorded_by_id
      t.uuid :equipment_id
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :applications, :application_date
    add_index :applications, :applied_by_id
    add_index :applications, :equipment_id
    add_foreign_key :applications, :employees, column: :applied_by_id, on_delete: :nullify
    add_foreign_key :applications, :users, column: :recorded_by_id, on_delete: :nullify
    add_foreign_key :applications, :equipment, on_delete: :nullify

    # Application Products
    create_table :application_products, id: :uuid do |t|
      t.uuid :application_id, null: false
      t.string :product_name, limit: 200, null: false
      t.string :epa_registration_number, limit: 50
      t.string :product_type, limit: 30
      t.decimal :rate, precision: 10, scale: 4, null: false
      t.string :rate_unit, limit: 30
      t.decimal :total_amount, precision: 10, scale: 4
      t.string :active_ingredient, limit: 200
      t.decimal :active_ingredient_percentage, precision: 5, scale: 2
      t.text :notes
      t.timestamps
    end
    add_index :application_products, :application_id
    add_foreign_key :application_products, :applications, on_delete: :cascade

    # Weather Data
    create_table :weather_data, id: :uuid do |t|
      t.date :weather_date, null: false
      t.decimal :temp_high_f, precision: 5, scale: 2
      t.decimal :temp_low_f, precision: 5, scale: 2
      t.decimal :temp_avg_f, precision: 5, scale: 2
      t.decimal :precipitation_inches, precision: 5, scale: 3
      t.integer :humidity_avg_percent
      t.integer :wind_speed_avg_mph
      t.integer :wind_speed_max_mph
      t.string :data_source, limit: 50, default: 'manual'
      t.uuid :recorded_by_id
      t.text :notes
      t.timestamps
    end
    add_index :weather_data, :weather_date, unique: true
    add_foreign_key :weather_data, :users, column: :recorded_by_id, on_delete: :nullify

    # Growing Degree Days
    create_table :growing_degree_days, id: :uuid do |t|
      t.date :gdd_date, null: false
      t.decimal :base_temperature_f, precision: 5, scale: 2, default: 50.0
      t.decimal :daily_gdd, precision: 8, scale: 4
      t.decimal :cumulative_gdd, precision: 10, scale: 4
      t.uuid :weather_data_id
      t.timestamps
    end
    add_index :growing_degree_days, :gdd_date, unique: true
    add_foreign_key :growing_degree_days, :weather_data, column: :weather_data_id, on_delete: :nullify

    # Soil Moisture Readings
    create_table :soil_moisture_readings, id: :uuid do |t|
      t.datetime :reading_date, null: false
      t.string :location_name, limit: 200
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.decimal :moisture_percentage, precision: 5, scale: 2, null: false
      t.integer :depth_inches
      t.string :sensor_id, limit: 50
      t.uuid :recorded_by_id
      t.text :notes
      t.timestamps
    end
    add_index :soil_moisture_readings, :reading_date
    add_foreign_key :soil_moisture_readings, :users, column: :recorded_by_id, on_delete: :nullify

    # Daily Notes
    create_table :daily_notes, id: :uuid do |t|
      t.date :note_date
      t.string :note_type, limit: 20, default: 'daily'
      t.string :title, limit: 200
      t.text :content, null: false
      t.boolean :is_pinned, default: false
      t.boolean :show_on_display_board, default: true
      t.uuid :created_by_id
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :daily_notes, :note_date
    add_foreign_key :daily_notes, :users, column: :created_by_id, on_delete: :nullify

    # Geo Notes
    create_table :geo_notes, id: :uuid do |t|
      t.string :title, limit: 200, null: false
      t.text :description
      t.decimal :latitude, precision: 10, scale: 6, null: false
      t.decimal :longitude, precision: 10, scale: 6, null: false
      t.string :location_name, limit: 200
      t.string :photo_url, limit: 500
      t.string :issue_type, limit: 50
      t.string :status, limit: 20, default: 'open'
      t.datetime :resolved_at
      t.uuid :resolved_by_id
      t.boolean :show_on_display_board, default: true
      t.integer :read_count, default: 0
      t.uuid :created_by_id
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :geo_notes, [ :latitude, :longitude ]
    add_index :geo_notes, :status
    add_foreign_key :geo_notes, :users, column: :resolved_by_id, on_delete: :nullify
    add_foreign_key :geo_notes, :users, column: :created_by_id, on_delete: :nullify

    # Reports
    create_table :reports, id: :uuid do |t|
      t.string :name, limit: 200, null: false
      t.string :report_type, limit: 50, null: false
      t.text :description
      t.text :config_json
      t.boolean :is_scheduled, default: false
      t.string :schedule_frequency, limit: 20
      t.string :email_recipients, limit: 1000
      t.uuid :created_by_id
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :reports, :report_type
    add_foreign_key :reports, :users, column: :created_by_id, on_delete: :nullify

    # Report Schedules
    create_table :report_schedules, id: :uuid do |t|
      t.uuid :report_id, null: false
      t.string :frequency, limit: 20, null: false
      t.integer :day_of_week
      t.integer :day_of_month
      t.time :time_of_day
      t.datetime :last_run_at
      t.datetime :next_run_at
      t.boolean :is_active, default: true
      t.timestamps
    end
    add_index :report_schedules, :report_id
    add_index :report_schedules, :last_run_at
    add_index :report_schedules, :next_run_at
    add_foreign_key :report_schedules, :reports, on_delete: :cascade

    # Notifications
    create_table :notifications, id: :uuid do |t|
      t.uuid :user_id, null: false
      t.string :notification_type, limit: 50, null: false
      t.string :title, limit: 200, null: false
      t.text :message
      t.string :notifiable_type, limit: 100
      t.uuid :notifiable_id
      t.boolean :is_read, default: false
      t.datetime :read_at
      t.timestamps
    end
    add_index :notifications, :user_id
    add_index :notifications, :is_read
    add_index :notifications, [ :notifiable_type, :notifiable_id ]
    add_foreign_key :notifications, :users, on_delete: :cascade

    # Attachments
    create_table :attachments, id: :uuid do |t|
      t.string :attachable_type, limit: 100, null: false
      t.uuid :attachable_id, null: false
      t.string :file_name, limit: 255, null: false
      t.string :file_url, limit: 500, null: false
      t.string :file_type, limit: 100
      t.bigint :file_size_bytes
      t.string :uploaded_by_type, limit: 100
      t.uuid :uploaded_by_id
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :attachments, [ :attachable_type, :attachable_id ]

    # Overtime Rules
    create_table :overtime_rules, id: :uuid do |t|
      t.uuid :employee_id, null: false
      t.decimal :weekly_overtime_threshold, precision: 5, scale: 2, default: 40.00
      t.decimal :weekly_overtime_multiplier, precision: 3, scale: 2, default: 1.50
      t.decimal :daily_overtime_threshold, precision: 5, scale: 2, default: 8.00
      t.decimal :daily_overtime_multiplier, precision: 3, scale: 2, default: 1.50
      t.decimal :saturday_multiplier, precision: 3, scale: 2, default: 1.00
      t.decimal :sunday_multiplier, precision: 3, scale: 2, default: 1.50
      t.decimal :double_time_threshold, precision: 5, scale: 2
      t.decimal :double_time_multiplier, precision: 3, scale: 2, default: 2.00
      t.boolean :auto_deduct_lunch, default: true
      t.integer :lunch_deduction_minutes, default: 30
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :overtime_rules, :employee_id
    add_foreign_key :overtime_rules, :employees, on_delete: :cascade

    # Employee Schedules
    create_table :employee_schedules, id: :uuid do |t|
      t.uuid :employee_id, null: false
      t.date :schedule_date, null: false
      t.integer :day_of_week, null: false
      t.time :shift_start
      t.time :shift_end
      t.boolean :is_split_shift, default: false
      t.time :split_shift_start
      t.time :split_shift_end
      t.string :status, limit: 20, default: 'scheduled'
      t.decimal :scheduled_hours, precision: 5, scale: 2
      t.text :notes
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :employee_schedules, :employee_id
    add_index :employee_schedules, :schedule_date
    add_index :employee_schedules, [ :employee_id, :schedule_date ], unique: true
    add_foreign_key :employee_schedules, :employees, on_delete: :cascade

    # Shift Templates
    create_table :shift_templates, id: :uuid do |t|
      t.uuid :employee_id
      t.string :name, limit: 100, null: false
      t.time :sunday_start
      t.time :sunday_end
      t.boolean :sunday_off, default: false
      t.time :monday_start
      t.time :monday_end
      t.boolean :monday_off, default: false
      t.time :tuesday_start
      t.time :tuesday_end
      t.boolean :tuesday_off, default: false
      t.time :wednesday_start
      t.time :wednesday_end
      t.boolean :wednesday_off, default: false
      t.time :thursday_start
      t.time :thursday_end
      t.boolean :thursday_off, default: false
      t.time :friday_start
      t.time :friday_end
      t.boolean :friday_off, default: false
      t.time :saturday_start
      t.time :saturday_end
      t.boolean :saturday_off, default: false
      t.boolean :is_active, default: true
      t.timestamps
      t.datetime :deleted_at
    end
    add_index :shift_templates, :employee_id
    add_foreign_key :shift_templates, :employees, on_delete: :cascade

    # Job Equipment (junction table)
    create_table :job_equipment, id: :uuid do |t|
      t.uuid :job_id, null: false
      t.uuid :equipment_id, null: false
      t.uuid :assigned_by_id
      t.datetime :assigned_at, default: -> { 'CURRENT_TIMESTAMP' }
      t.decimal :starting_hours, precision: 10, scale: 2
      t.decimal :ending_hours, precision: 10, scale: 2
      t.decimal :hours_used, precision: 10, scale: 2
      t.timestamps
    end
    add_index :job_equipment, :job_id
    add_index :job_equipment, :equipment_id
    add_index :job_equipment, [ :job_id, :equipment_id ], unique: true
    add_foreign_key :job_equipment, :jobs, on_delete: :cascade
    add_foreign_key :job_equipment, :equipment, on_delete: :cascade
    add_foreign_key :job_equipment, :users, column: :assigned_by_id, on_delete: :nullify
  end
end
