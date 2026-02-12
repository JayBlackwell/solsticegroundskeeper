# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Clean up existing data (development only)
if Rails.env.development?
  puts "Cleaning existing data..."
  # Use raw SQL to avoid model table name issues
  ActiveRecord::Base.connection.execute("TRUNCATE TABLE application_products, applications, attachments, certifications, daily_notes,
    employee_certifications, employee_schedules, employees, equipment_hour_readings, fuel_entries, geo_notes, growing_degree_days,
    inventory_items, job_equipment, jobs, notifications, overtime_rules, report_schedules, reports,
    safety_card_items, safety_card_signatures, safety_cards, shift_templates, soil_moisture_readings,
    task_groups, tasks, teams, time_entries, work_order_parts, work_orders, equipment_categories, equipment, departments, users RESTART IDENTITY CASCADE")
end

# Create admin user
puts "Creating users..."
admin = User.create!(
  email: "admin@solsticegrounds.com",
  password: "password123",
  password_confirmation: "password123"
)

user1 = User.create!(
  email: "supervisor@solsticegrounds.com",
  password: "password123",
  password_confirmation: "password123"
)

user2 = User.create!(
  email: "employee@solsticegrounds.com",
  password: "password123",
  password_confirmation: "password123"
)

# Create departments
puts "Creating departments..."
maintenance_dept = Department.create!(
  name: "Grounds Maintenance",
  code: "MAINT",
  description: "Responsible for all course maintenance operations",
  is_active: true
)

equipment_dept = Department.create!(
  name: "Equipment Management",
  code: "EQUIP",
  description: "Manages all course equipment and machinery",
  is_active: true
)

# Create teams
puts "Creating teams..."
greens_team = Team.create!(
  department: maintenance_dept,
  name: "Greens Crew",
  color: "#00AA00",
  description: "Maintains all putting greens",
  is_active: true
)

fairways_team = Team.create!(
  department: maintenance_dept,
  name: "Fairways Crew",
  color: "#0066CC",
  description: "Maintains fairways and roughs",
  is_active: true
)

# Create employees
puts "Creating employees..."
admin_employee = Employee.create!(
  user: admin,
  employee_number: "EMP000",
  first_name: "Admin",
  last_name: "User",
  email: "admin@solsticegrounds.com",
  phone: "555-0100",
  hire_date: 3.years.ago,
  role: :admin,
  status: :active,
  hourly_wage: 45.00,
  employment_type: "full_time",
  department: maintenance_dept
)

supervisor = Employee.create!(
  user: user1,
  employee_number: "EMP001",
  first_name: "John",
  last_name: "Supervisor",
  email: "supervisor@solsticegrounds.com",
  phone: "555-0101",
  hire_date: 2.years.ago,
  role: :crew_leader,
  status: :active,
  hourly_wage: 28.50,
  employment_type: "full_time",
  department: maintenance_dept,
  team: greens_team
)

worker1 = Employee.create!(
  user: user2,
  employee_number: "EMP002",
  first_name: "Mike",
  last_name: "Worker",
  email: "employee@solsticegrounds.com",
  phone: "555-0102",
  hire_date: 1.year.ago,
  role: :crew_member,
  status: :active,
  hourly_wage: 18.50,
  employment_type: "full_time",
  department: maintenance_dept,
  team: greens_team
)

worker2 = Employee.create!(
  employee_number: "EMP003",
  first_name: "Sarah",
  last_name: "Jones",
  phone: "555-0103",
  hire_date: 6.months.ago,
  role: :crew_member,
  status: :active,
  hourly_wage: 17.00,
  employment_type: "part_time",
  department: maintenance_dept,
  team: fairways_team
)

# Create task groups
puts "Creating task groups..."
daily_tasks = TaskGroup.create!(
  name: "Daily Maintenance",
  description: "Tasks performed every day",
  color: "#FF6633",
  is_active: true
)

weekly_tasks = TaskGroup.create!(
  name: "Weekly Maintenance",
  description: "Tasks performed weekly",
  color: "#005279",
  is_active: true
)

# Create tasks
puts "Creating tasks..."
Task.create!([
  {
    name: "Mow Greens",
    description: "Mow all 18 greens",
    task_group: daily_tasks,
    estimated_hours: 2.0,
    is_active: true,
    sort_order: 1
  },
  {
    name: "Change Cups",
    description: "Change hole locations on all greens",
    task_group: daily_tasks,
    estimated_hours: 1.0,
    is_active: true,
    sort_order: 2
  },
  {
    name: "Mow Fairways",
    description: "Mow fairways on designated holes",
    task_group: daily_tasks,
    estimated_hours: 4.0,
    is_active: true,
    sort_order: 3
  },
  {
    name: "Rake Bunkers",
    description: "Rake and maintain all bunkers",
    task_group: daily_tasks,
    estimated_hours: 1.5,
    is_active: true,
    sort_order: 4
  },
  {
    name: "Fertilize Greens",
    description: "Apply fertilizer to greens per schedule",
    task_group: weekly_tasks,
    estimated_hours: 3.0,
    is_active: true,
    sort_order: 5
  }
])

# Create equipment categories
puts "Creating equipment categories..."
mower_category = EquipmentCategory.create!(
  name: "Mowers",
  description: "All types of mowing equipment"
)

utility_category = EquipmentCategory.create!(
  name: "Utility Vehicles",
  description: "Golf carts and utility vehicles"
)

# Create equipment
puts "Creating equipment..."
eq1 = Equipment.create!(
  equipment_number: "EQ001",
  name: "Toro Greensmaster",
  equipment_category: mower_category,
  manufacturer: "Toro",
  model: "Greensmaster 3150",
  year: 2020,
  serial_number: "GM3150-2020-001",
  fuel_type: "gasoline",
  is_active: true,
  sort_order: 1
)

eq2 = Equipment.create!(
  equipment_number: "EQ002",
  name: "Fairway Mower",
  equipment_category: mower_category,
  manufacturer: "John Deere",
  model: "7500A",
  year: 2019,
  serial_number: "JD7500-2019-002",
  fuel_type: "diesel",
  is_active: true,
  sort_order: 2
)

# Create certifications
puts "Creating certifications..."
pesticide_cert = Certification.create!(
  name: "Pesticide Applicator License",
  description: "Required for applying pesticides and fertilizers"
)

puts "✅ Seed data created successfully!"
puts "
📊 Summary:
- Users: #{User.count}
- Departments: #{Department.count}
- Teams: #{Team.count}
- Employees: #{Employee.count}
- Tasks: #{Task.count}
- Task Groups: #{TaskGroup.count}
- Equipment: #{Equipment.count}
- Equipment Categories: #{EquipmentCategory.count}
- Work Orders: #{WorkOrder.count}
- Certifications: #{Certification.count}

🔐 Login credentials:
- Admin: admin@solsticegrounds.com / password123
- Supervisor: supervisor@solsticegrounds.com / password123
- Employee: employee@solsticegrounds.com / password123
"

# Height of Cut Areas
puts "Creating HOC Areas..."
HocArea.find_or_create_by!(name: "Greens") do |area|
  area.measurement_unit = "inches"
  area.sort_order = 1
  area.is_active = true
end

HocArea.find_or_create_by!(name: "Tees") do |area|
  area.measurement_unit = "inches"
  area.sort_order = 2
  area.is_active = true
end

HocArea.find_or_create_by!(name: "Fairways") do |area|
  area.measurement_unit = "inches"
  area.sort_order = 3
  area.is_active = true
end

HocArea.find_or_create_by!(name: "Roughs") do |area|
  area.measurement_unit = "inches"
  area.sort_order = 4
  area.is_active = true
end

puts "HOC Areas created successfully!"

# Pin Locations
puts "Creating Pin Locations..."
PinLocation.find_or_create_by!(name: "Front")
PinLocation.find_or_create_by!(name: "Middle")
PinLocation.find_or_create_by!(name: "Back")
PinLocation.find_or_create_by!(name: "Front Left")
PinLocation.find_or_create_by!(name: "Front Right")
PinLocation.find_or_create_by!(name: "Back Left")
PinLocation.find_or_create_by!(name: "Back Right")

puts "Pin Locations created successfully!"

# Mow Patterns
puts "Creating Mow Patterns..."
MowPattern.find_or_create_by!(name: "Greens", area_type: "greens") do |pattern|
  pattern.description = "Mowing pattern for greens"
  pattern.sort_order = 1
  pattern.is_active = true
end

MowPattern.find_or_create_by!(name: "Tees", area_type: "tees") do |pattern|
  pattern.description = "Mowing pattern for tees"
  pattern.sort_order = 2
  pattern.is_active = true
end

MowPattern.find_or_create_by!(name: "Fairways", area_type: "fairways") do |pattern|
  pattern.description = "Mowing pattern for fairways"
  pattern.sort_order = 3
  pattern.is_active = true
end

MowPattern.find_or_create_by!(name: "Roughs", area_type: "roughs") do |pattern|
  pattern.description = "Mowing pattern for roughs"
  pattern.sort_order = 4
  pattern.is_active = true
end

puts "Mow Patterns created successfully!"
