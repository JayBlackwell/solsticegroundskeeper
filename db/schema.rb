# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_02_11_155925) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "application_products", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "application_id", null: false
    t.string "product_name", limit: 200, null: false
    t.string "epa_registration_number", limit: 50
    t.string "product_type", limit: 30
    t.decimal "rate", precision: 10, scale: 4, null: false
    t.string "rate_unit", limit: 30
    t.decimal "total_amount", precision: 10, scale: 4
    t.string "active_ingredient", limit: 200
    t.decimal "active_ingredient_percentage", precision: 5, scale: 2
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["application_id"], name: "index_application_products_on_application_id"
  end

  create_table "applications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "application_date", null: false
    t.string "application_type", limit: 30, null: false
    t.string "area_name", limit: 200
    t.decimal "area_size", precision: 10, scale: 2
    t.string "area_unit", limit: 20, default: "sqft"
    t.decimal "temperature_f", precision: 5, scale: 2
    t.integer "wind_speed_mph"
    t.string "wind_direction", limit: 10
    t.integer "humidity_percent"
    t.uuid "applied_by_id"
    t.uuid "recorded_by_id"
    t.uuid "equipment_id"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["application_date"], name: "index_applications_on_application_date"
    t.index ["applied_by_id"], name: "index_applications_on_applied_by_id"
    t.index ["equipment_id"], name: "index_applications_on_equipment_id"
  end

  create_table "attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "attachable_type", limit: 100, null: false
    t.uuid "attachable_id", null: false
    t.string "file_name", limit: 255, null: false
    t.string "file_url", limit: 500, null: false
    t.string "file_type", limit: 100
    t.bigint "file_size_bytes"
    t.string "uploaded_by_type", limit: 100
    t.uuid "uploaded_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["attachable_type", "attachable_id"], name: "index_attachments_on_attachable_type_and_attachable_id"
  end

  create_table "certifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 200, null: false
    t.text "description"
    t.string "certification_type", limit: 50
    t.integer "validity_period_days"
    t.boolean "requires_renewal", default: true
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["name"], name: "index_certifications_on_name", unique: true
  end

  create_table "daily_notes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "note_date"
    t.string "note_type", limit: 20, default: "daily"
    t.string "title", limit: 200
    t.text "content", null: false
    t.boolean "is_pinned", default: false
    t.boolean "show_on_display_board", default: true
    t.uuid "created_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["note_date"], name: "index_daily_notes_on_note_date"
  end

  create_table "departments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.string "code", limit: 20
    t.text "description"
    t.uuid "manager_id"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["code"], name: "index_departments_on_code", unique: true
    t.index ["deleted_at"], name: "index_departments_on_deleted_at"
  end

  create_table "employee_certifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "employee_id", null: false
    t.uuid "certification_id", null: false
    t.date "issue_date", null: false
    t.date "expiration_date"
    t.string "certification_number", limit: 100
    t.string "status", limit: 20, default: "active"
    t.boolean "is_expired", default: false
    t.string "document_url", limit: 500
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["certification_id"], name: "index_employee_certifications_on_certification_id"
    t.index ["employee_id", "certification_id"], name: "idx_on_employee_id_certification_id_84078de7a3"
    t.index ["employee_id"], name: "index_employee_certifications_on_employee_id"
    t.index ["status"], name: "index_employee_certifications_on_status"
  end

  create_table "employee_schedules", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "employee_id", null: false
    t.date "schedule_date", null: false
    t.integer "day_of_week", null: false
    t.time "shift_start"
    t.time "shift_end"
    t.boolean "is_split_shift", default: false
    t.time "split_shift_start"
    t.time "split_shift_end"
    t.string "status", limit: 20, default: "scheduled"
    t.decimal "scheduled_hours", precision: 5, scale: 2
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["employee_id", "schedule_date"], name: "index_employee_schedules_on_employee_id_and_schedule_date", unique: true
    t.index ["employee_id"], name: "index_employee_schedules_on_employee_id"
    t.index ["schedule_date"], name: "index_employee_schedules_on_schedule_date"
  end

  create_table "employees", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id"
    t.string "employee_number", limit: 50, null: false
    t.string "first_name", limit: 100, null: false
    t.string "last_name", limit: 100, null: false
    t.string "email", limit: 255
    t.string "phone", limit: 20
    t.string "mobile", limit: 20
    t.string "photo_url", limit: 500
    t.date "date_of_birth"
    t.date "hire_date"
    t.date "termination_date"
    t.integer "role", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.decimal "hourly_wage", precision: 10, scale: 2
    t.decimal "salary_annual", precision: 12, scale: 2
    t.string "employment_type", limit: 20
    t.uuid "department_id"
    t.uuid "team_id"
    t.string "group_color", limit: 7
    t.string "language", limit: 10, default: "en"
    t.boolean "show_on_display_board", default: true
    t.boolean "mobile_app_access", default: false
    t.boolean "kiosk_access", default: false
    t.string "kiosk_pin", limit: 6
    t.uuid "current_job_id"
    t.datetime "clocked_in_at"
    t.text "notes"
    t.boolean "notes_locked", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_employees_on_deleted_at"
    t.index ["department_id"], name: "index_employees_on_department_id"
    t.index ["employee_number"], name: "index_employees_on_employee_number", unique: true
    t.index ["status"], name: "index_employees_on_status"
    t.index ["team_id"], name: "index_employees_on_team_id"
    t.index ["user_id"], name: "index_employees_on_user_id"
  end

  create_table "equipment", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 200, null: false
    t.string "equipment_number", limit: 50, null: false
    t.string "nickname", limit: 100
    t.uuid "equipment_category_id"
    t.string "manufacturer", limit: 100
    t.string "model", limit: 100
    t.integer "year"
    t.string "serial_number", limit: 100
    t.decimal "current_hours", precision: 10, scale: 2, default: "0.0"
    t.decimal "starting_hours", precision: 10, scale: 2, default: "0.0"
    t.boolean "track_hours", default: true
    t.string "fuel_type", limit: 20
    t.decimal "fuel_capacity_gallons", precision: 6, scale: 2
    t.decimal "height_of_cut", precision: 5, scale: 3
    t.string "hoc_unit", limit: 10, default: "inches"
    t.date "last_service_date"
    t.date "next_service_due_date"
    t.decimal "service_interval_hours", precision: 8, scale: 2
    t.string "maintenance_status", limit: 20, default: "good"
    t.string "color", limit: 7
    t.integer "sort_order", default: 0
    t.integer "status", default: 0, null: false
    t.string "photo_url", limit: 500
    t.boolean "is_favorite", default: false
    t.boolean "show_on_display_board", default: true
    t.boolean "is_active", default: true
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_equipment_on_deleted_at"
    t.index ["equipment_category_id"], name: "index_equipment_on_equipment_category_id"
    t.index ["equipment_number"], name: "index_equipment_on_equipment_number", unique: true
    t.index ["maintenance_status"], name: "index_equipment_on_maintenance_status"
    t.index ["status"], name: "index_equipment_on_status"
  end

  create_table "equipment_categories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.text "description"
    t.string "color", limit: 7
    t.integer "sort_order", default: 0
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["name"], name: "index_equipment_categories_on_name", unique: true
  end

  create_table "equipment_hour_readings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "equipment_id", null: false
    t.uuid "recorded_by_id"
    t.decimal "hour_reading", precision: 10, scale: 2, null: false
    t.datetime "reading_date", null: false
    t.string "source", limit: 20, default: "manual"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["equipment_id", "reading_date"], name: "index_equipment_hour_readings_on_equipment_id_and_reading_date"
    t.index ["equipment_id"], name: "index_equipment_hour_readings_on_equipment_id"
    t.index ["reading_date"], name: "index_equipment_hour_readings_on_reading_date"
  end

  create_table "fuel_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "equipment_id", null: false
    t.uuid "recorded_by_id"
    t.decimal "gallons", precision: 8, scale: 2, null: false
    t.decimal "cost_per_gallon", precision: 6, scale: 3
    t.decimal "total_cost", precision: 10, scale: 2
    t.decimal "equipment_hours", precision: 10, scale: 2
    t.datetime "fill_date", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["equipment_id", "fill_date"], name: "index_fuel_entries_on_equipment_id_and_fill_date"
    t.index ["equipment_id"], name: "index_fuel_entries_on_equipment_id"
    t.index ["fill_date"], name: "index_fuel_entries_on_fill_date"
  end

  create_table "geo_notes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title", limit: 200, null: false
    t.text "description"
    t.decimal "latitude", precision: 10, scale: 6, null: false
    t.decimal "longitude", precision: 10, scale: 6, null: false
    t.string "location_name", limit: 200
    t.string "photo_url", limit: 500
    t.string "issue_type", limit: 50
    t.string "status", limit: 20, default: "open"
    t.datetime "resolved_at"
    t.uuid "resolved_by_id"
    t.boolean "show_on_display_board", default: true
    t.integer "read_count", default: 0
    t.uuid "created_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["latitude", "longitude"], name: "index_geo_notes_on_latitude_and_longitude"
    t.index ["status"], name: "index_geo_notes_on_status"
  end

  create_table "growing_degree_days", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "gdd_date", null: false
    t.decimal "base_temperature_f", precision: 5, scale: 2, default: "50.0"
    t.decimal "daily_gdd", precision: 8, scale: 4
    t.decimal "cumulative_gdd", precision: 10, scale: 4
    t.uuid "weather_data_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["gdd_date", "base_temperature_f"], name: "index_gdd_on_date_and_base_temp", unique: true
  end

  create_table "hoc_areas", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "measurement_unit", default: "inches", null: false
    t.integer "sort_order", default: 0, null: false
    t.boolean "is_active", default: true, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_hoc_areas_on_deleted_at"
    t.index ["sort_order"], name: "index_hoc_areas_on_sort_order"
  end

  create_table "hoc_readings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "hoc_area_id", null: false
    t.date "reading_date", null: false
    t.decimal "measurement", precision: 5, scale: 3, null: false
    t.text "notes"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_hoc_readings_on_deleted_at"
    t.index ["hoc_area_id", "reading_date"], name: "index_hoc_readings_on_hoc_area_id_and_reading_date"
    t.index ["hoc_area_id"], name: "index_hoc_readings_on_hoc_area_id"
    t.index ["reading_date"], name: "index_hoc_readings_on_reading_date"
  end

  create_table "inventory_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 200, null: false
    t.string "part_number", limit: 100
    t.string "sku", limit: 50
    t.text "description"
    t.string "category", limit: 100
    t.string "supplier_name", limit: 200
    t.string "supplier_part_number", limit: 100
    t.integer "quantity_on_hand", default: 0, null: false
    t.integer "reorder_point", default: 0
    t.integer "reorder_quantity", default: 1
    t.decimal "unit_cost", precision: 10, scale: 2
    t.string "cost_currency", limit: 3, default: "USD"
    t.string "location", limit: 100
    t.string "photo_url", limit: 500
    t.boolean "is_active", default: true
    t.boolean "low_stock_alert", default: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["part_number"], name: "index_inventory_items_on_part_number"
    t.index ["quantity_on_hand"], name: "index_inventory_items_on_quantity_on_hand"
  end

  create_table "job_equipment", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "job_id", null: false
    t.uuid "equipment_id", null: false
    t.uuid "assigned_by_id"
    t.datetime "assigned_at", default: -> { "CURRENT_TIMESTAMP" }
    t.decimal "starting_hours", precision: 10, scale: 2
    t.decimal "ending_hours", precision: 10, scale: 2
    t.decimal "hours_used", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["equipment_id"], name: "index_job_equipment_on_equipment_id"
    t.index ["job_id", "equipment_id"], name: "index_job_equipment_on_job_id_and_equipment_id", unique: true
    t.index ["job_id"], name: "index_job_equipment_on_job_id"
  end

  create_table "jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "task_id", null: false
    t.date "job_date", null: false
    t.uuid "employee_id"
    t.uuid "assigned_by_id"
    t.datetime "assigned_at"
    t.decimal "estimated_hours", precision: 5, scale: 2
    t.decimal "actual_hours", precision: 5, scale: 2
    t.integer "sequence_order", default: 0
    t.integer "priority", default: 1
    t.string "status", limit: 20, default: "pending"
    t.datetime "completed_at"
    t.text "notes"
    t.text "special_instructions"
    t.boolean "exclude_from_overtime", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.date "end_date"
    t.index ["deleted_at"], name: "index_jobs_on_deleted_at"
    t.index ["employee_id", "job_date"], name: "index_jobs_on_employee_and_date"
    t.index ["employee_id"], name: "index_jobs_on_employee_id"
    t.index ["job_date", "status", "priority"], name: "index_jobs_on_date_status_priority"
    t.index ["job_date"], name: "index_jobs_on_job_date"
    t.index ["status"], name: "index_jobs_on_status"
    t.index ["task_id"], name: "index_jobs_on_task_id"
  end

  create_table "mow_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "mow_pattern_id", null: false
    t.date "mow_date", null: false
    t.string "direction", null: false
    t.text "notes"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_mow_entries_on_deleted_at"
    t.index ["mow_date"], name: "index_mow_entries_on_mow_date"
    t.index ["mow_pattern_id", "mow_date"], name: "index_mow_entries_on_mow_pattern_id_and_mow_date"
    t.index ["mow_pattern_id"], name: "index_mow_entries_on_mow_pattern_id"
  end

  create_table "mow_patterns", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "area_type"
    t.boolean "is_active", default: true, null: false
    t.integer "sort_order", default: 0, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["area_type"], name: "index_mow_patterns_on_area_type"
    t.index ["deleted_at"], name: "index_mow_patterns_on_deleted_at"
    t.index ["sort_order"], name: "index_mow_patterns_on_sort_order"
  end

  create_table "notifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "notification_type", limit: 50, null: false
    t.string "title", limit: 200, null: false
    t.text "message"
    t.string "notifiable_type", limit: 100
    t.uuid "notifiable_id"
    t.boolean "is_read", default: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["is_read"], name: "index_notifications_on_is_read"
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable_type_and_notifiable_id"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "overtime_rules", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "employee_id", null: false
    t.decimal "weekly_overtime_threshold", precision: 5, scale: 2, default: "40.0"
    t.decimal "weekly_overtime_multiplier", precision: 3, scale: 2, default: "1.5"
    t.decimal "daily_overtime_threshold", precision: 5, scale: 2, default: "8.0"
    t.decimal "daily_overtime_multiplier", precision: 3, scale: 2, default: "1.5"
    t.decimal "saturday_multiplier", precision: 3, scale: 2, default: "1.0"
    t.decimal "sunday_multiplier", precision: 3, scale: 2, default: "1.5"
    t.decimal "double_time_threshold", precision: 5, scale: 2
    t.decimal "double_time_multiplier", precision: 3, scale: 2, default: "2.0"
    t.boolean "auto_deduct_lunch", default: true
    t.integer "lunch_deduction_minutes", default: 30
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["employee_id"], name: "index_overtime_rules_on_employee_id"
  end

  create_table "pin_locations", force: :cascade do |t|
    t.string "name"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "pin_placements", force: :cascade do |t|
    t.bigint "pin_location_id", null: false
    t.date "placement_date"
    t.integer "hole_number"
    t.text "notes"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pin_location_id"], name: "index_pin_placements_on_pin_location_id"
  end

  create_table "report_schedules", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "report_id", null: false
    t.string "frequency", limit: 20, null: false
    t.integer "day_of_week"
    t.integer "day_of_month"
    t.time "time_of_day"
    t.datetime "last_run_at"
    t.datetime "next_run_at"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["last_run_at"], name: "index_report_schedules_on_last_run_at"
    t.index ["next_run_at"], name: "index_report_schedules_on_next_run_at"
    t.index ["report_id"], name: "index_report_schedules_on_report_id"
  end

  create_table "reports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 200, null: false
    t.string "report_type", limit: 50, null: false
    t.text "description"
    t.text "config_json"
    t.boolean "is_scheduled", default: false
    t.string "schedule_frequency", limit: 20
    t.string "email_recipients", limit: 1000
    t.uuid "created_by_id"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["report_type"], name: "index_reports_on_report_type"
  end

  create_table "safety_card_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "safety_card_id", null: false
    t.string "item_text", limit: 500, null: false
    t.integer "sequence_order", default: 0
    t.boolean "is_checked", default: false
    t.uuid "checked_by_id"
    t.datetime "checked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["safety_card_id"], name: "index_safety_card_items_on_safety_card_id"
  end

  create_table "safety_card_signatures", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "safety_card_id", null: false
    t.uuid "employee_id", null: false
    t.string "signature_data", limit: 5000
    t.datetime "signed_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_safety_card_signatures_on_employee_id"
    t.index ["safety_card_id", "employee_id"], name: "index_safety_card_signatures_on_safety_card_id_and_employee_id", unique: true
    t.index ["safety_card_id"], name: "index_safety_card_signatures_on_safety_card_id"
  end

  create_table "safety_cards", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title", limit: 200, null: false
    t.text "description"
    t.date "card_date", null: false
    t.string "status", limit: 20, default: "draft"
    t.integer "total_items", default: 0
    t.integer "completed_items", default: 0
    t.boolean "is_completed", default: false
    t.datetime "completed_at"
    t.uuid "created_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["card_date"], name: "index_safety_cards_on_card_date"
    t.index ["is_completed"], name: "index_safety_cards_on_is_completed"
  end

  create_table "shift_templates", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "employee_id"
    t.string "name", limit: 100, null: false
    t.time "sunday_start"
    t.time "sunday_end"
    t.boolean "sunday_off", default: false
    t.time "monday_start"
    t.time "monday_end"
    t.boolean "monday_off", default: false
    t.time "tuesday_start"
    t.time "tuesday_end"
    t.boolean "tuesday_off", default: false
    t.time "wednesday_start"
    t.time "wednesday_end"
    t.boolean "wednesday_off", default: false
    t.time "thursday_start"
    t.time "thursday_end"
    t.boolean "thursday_off", default: false
    t.time "friday_start"
    t.time "friday_end"
    t.boolean "friday_off", default: false
    t.time "saturday_start"
    t.time "saturday_end"
    t.boolean "saturday_off", default: false
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["employee_id"], name: "index_shift_templates_on_employee_id"
  end

  create_table "soil_moisture_readings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "reading_date", null: false
    t.string "location_name", limit: 200
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.decimal "moisture_percentage", precision: 5, scale: 2, null: false
    t.integer "depth_inches"
    t.string "sensor_id", limit: 50
    t.uuid "recorded_by_id"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reading_date"], name: "index_soil_moisture_readings_on_reading_date"
  end

  create_table "task_groups", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.text "description"
    t.string "color", limit: 7
    t.integer "sort_order", default: 0
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_task_groups_on_deleted_at"
  end

  create_table "tasks", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", limit: 200, null: false
    t.string "short_name", limit: 50
    t.text "description"
    t.uuid "task_group_id"
    t.string "subgroup", limit: 100
    t.decimal "estimated_hours", precision: 5, scale: 2
    t.boolean "is_recurring", default: false
    t.string "recurrence_pattern", limit: 50
    t.string "color", limit: 7
    t.integer "sort_order", default: 0
    t.boolean "is_favorite", default: false
    t.boolean "is_active", default: true
    t.boolean "is_seasonal", default: false
    t.integer "season_start_month"
    t.integer "season_end_month"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["is_active"], name: "index_tasks_on_is_active"
    t.index ["task_group_id"], name: "index_tasks_on_task_group_id"
  end

  create_table "teams", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "department_id", null: false
    t.string "name", limit: 100, null: false
    t.string "color", limit: 7
    t.text "description"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_teams_on_deleted_at"
    t.index ["department_id"], name: "index_teams_on_department_id"
  end

  create_table "time_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "employee_id", null: false
    t.uuid "job_id"
    t.datetime "clock_in_at", null: false
    t.datetime "clock_out_at"
    t.integer "duration_minutes"
    t.integer "break_minutes", default: 0
    t.boolean "lunch_deducted", default: false
    t.string "entry_method", limit: 20
    t.decimal "clock_in_latitude", precision: 10, scale: 6
    t.decimal "clock_in_longitude", precision: 10, scale: 6
    t.decimal "clock_out_latitude", precision: 10, scale: 6
    t.decimal "clock_out_longitude", precision: 10, scale: 6
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["clock_in_at"], name: "index_time_entries_on_clock_in_at"
    t.index ["employee_id"], name: "index_time_entries_on_employee_id"
    t.index ["job_id"], name: "index_time_entries_on_job_id"
  end

  create_table "user_preferences", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "preference_key", null: false
    t.text "preference_value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "preference_key"], name: "index_user_preferences_on_user_id_and_preference_key", unique: true
    t.index ["user_id"], name: "index_user_preferences_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.integer "role", default: 0, null: false
    t.string "first_name", limit: 100
    t.string "last_name", limit: 100
    t.string "phone", limit: 20
    t.string "language", limit: 10, default: "en"
    t.string "time_zone", limit: 50, default: "America/New_York"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["deleted_at"], name: "index_users_on_deleted_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  create_table "weather_data", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "weather_date", null: false
    t.decimal "temp_high_f", precision: 5, scale: 2
    t.decimal "temp_low_f", precision: 5, scale: 2
    t.decimal "temp_avg_f", precision: 5, scale: 2
    t.decimal "precipitation_inches", precision: 5, scale: 3
    t.integer "humidity_avg_percent"
    t.integer "wind_speed_avg_mph"
    t.integer "wind_speed_max_mph"
    t.string "data_source", limit: 50, default: "manual"
    t.uuid "recorded_by_id"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["weather_date"], name: "index_weather_data_on_weather_date", unique: true
  end

  create_table "work_order_parts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "work_order_id", null: false
    t.uuid "inventory_item_id"
    t.string "part_name", limit: 200, null: false
    t.string "part_number", limit: 100
    t.integer "quantity", default: 1, null: false
    t.decimal "unit_cost", precision: 10, scale: 2
    t.decimal "total_cost", precision: 10, scale: 2
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["inventory_item_id"], name: "index_work_order_parts_on_inventory_item_id"
    t.index ["work_order_id"], name: "index_work_order_parts_on_work_order_id"
  end

  create_table "work_orders", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "equipment_id", null: false
    t.string "work_order_number", limit: 50, null: false
    t.string "title", limit: 200, null: false
    t.text "description"
    t.uuid "assigned_to_id"
    t.uuid "created_by_id"
    t.date "due_date"
    t.integer "priority", default: 2
    t.decimal "estimated_hours", precision: 5, scale: 2
    t.decimal "actual_hours", precision: 5, scale: 2
    t.string "status", limit: 20, default: "open"
    t.datetime "started_at"
    t.datetime "completed_at"
    t.string "work_order_type", limit: 30, default: "repair"
    t.decimal "labor_cost", precision: 10, scale: 2
    t.decimal "parts_cost", precision: 10, scale: 2
    t.decimal "total_cost", precision: 10, scale: 2
    t.decimal "equipment_hours_at_completion", precision: 10, scale: 2
    t.boolean "is_scheduled_maintenance", default: false
    t.text "completion_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["assigned_to_id"], name: "index_work_orders_on_assigned_to_id"
    t.index ["deleted_at"], name: "index_work_orders_on_deleted_at"
    t.index ["due_date"], name: "index_work_orders_on_due_date"
    t.index ["equipment_id"], name: "index_work_orders_on_equipment_id"
    t.index ["status"], name: "index_work_orders_on_status"
    t.index ["work_order_number"], name: "index_work_orders_on_work_order_number", unique: true
  end

  add_foreign_key "application_products", "applications", on_delete: :cascade
  add_foreign_key "applications", "employees", column: "applied_by_id", on_delete: :nullify
  add_foreign_key "applications", "equipment", on_delete: :nullify
  add_foreign_key "applications", "users", column: "recorded_by_id", on_delete: :nullify
  add_foreign_key "daily_notes", "users", column: "created_by_id", on_delete: :nullify
  add_foreign_key "departments", "employees", column: "manager_id", on_delete: :nullify
  add_foreign_key "employee_certifications", "certifications", on_delete: :cascade
  add_foreign_key "employee_certifications", "employees", on_delete: :cascade
  add_foreign_key "employee_schedules", "employees", on_delete: :cascade
  add_foreign_key "employees", "departments", on_delete: :nullify
  add_foreign_key "employees", "teams", on_delete: :nullify
  add_foreign_key "employees", "users", on_delete: :nullify
  add_foreign_key "equipment", "equipment_categories", on_delete: :nullify
  add_foreign_key "equipment_hour_readings", "equipment", on_delete: :cascade
  add_foreign_key "equipment_hour_readings", "users", column: "recorded_by_id", on_delete: :nullify
  add_foreign_key "fuel_entries", "equipment", on_delete: :cascade
  add_foreign_key "fuel_entries", "users", column: "recorded_by_id", on_delete: :nullify
  add_foreign_key "geo_notes", "users", column: "created_by_id", on_delete: :nullify
  add_foreign_key "geo_notes", "users", column: "resolved_by_id", on_delete: :nullify
  add_foreign_key "growing_degree_days", "weather_data", column: "weather_data_id", on_delete: :nullify
  add_foreign_key "hoc_readings", "hoc_areas"
  add_foreign_key "job_equipment", "equipment", on_delete: :cascade
  add_foreign_key "job_equipment", "jobs", on_delete: :cascade
  add_foreign_key "job_equipment", "users", column: "assigned_by_id", on_delete: :nullify
  add_foreign_key "jobs", "employees", on_delete: :nullify
  add_foreign_key "jobs", "tasks", on_delete: :restrict
  add_foreign_key "jobs", "users", column: "assigned_by_id", on_delete: :nullify
  add_foreign_key "mow_entries", "mow_patterns"
  add_foreign_key "notifications", "users", on_delete: :cascade
  add_foreign_key "overtime_rules", "employees", on_delete: :cascade
  add_foreign_key "pin_placements", "pin_locations"
  add_foreign_key "report_schedules", "reports", on_delete: :cascade
  add_foreign_key "reports", "users", column: "created_by_id", on_delete: :nullify
  add_foreign_key "safety_card_items", "safety_cards", on_delete: :cascade
  add_foreign_key "safety_card_items", "users", column: "checked_by_id", on_delete: :nullify
  add_foreign_key "safety_card_signatures", "employees", on_delete: :cascade
  add_foreign_key "safety_card_signatures", "safety_cards", on_delete: :cascade
  add_foreign_key "safety_cards", "users", column: "created_by_id", on_delete: :nullify
  add_foreign_key "shift_templates", "employees", on_delete: :cascade
  add_foreign_key "soil_moisture_readings", "users", column: "recorded_by_id", on_delete: :nullify
  add_foreign_key "tasks", "task_groups", on_delete: :nullify
  add_foreign_key "teams", "departments", on_delete: :cascade
  add_foreign_key "time_entries", "employees", on_delete: :cascade
  add_foreign_key "time_entries", "jobs", on_delete: :nullify
  add_foreign_key "user_preferences", "users"
  add_foreign_key "weather_data", "users", column: "recorded_by_id", on_delete: :nullify
  add_foreign_key "work_order_parts", "inventory_items", on_delete: :nullify
  add_foreign_key "work_order_parts", "work_orders", on_delete: :cascade
  add_foreign_key "work_orders", "employees", column: "assigned_to_id", on_delete: :nullify
  add_foreign_key "work_orders", "equipment", on_delete: :restrict
  add_foreign_key "work_orders", "users", column: "created_by_id", on_delete: :nullify
end
