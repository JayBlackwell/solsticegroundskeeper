# frozen_string_literal: true

class TimeClockController < ApplicationController
  def index
    @employees = Employee.active.order(:last_name, :first_name)
    @current_entries = TimeEntry.open_entries.includes(:employee).ordered_by_clock_in
    @today_entries = TimeEntry.on_date(Date.current).includes(:employee).ordered_by_clock_in
  end

  def clock_in
    @employee = Employee.find(params[:employee_id])

    # Check if employee already has an open entry
    if @employee.current_time_entry.present?
      redirect_to time_clock_index_path, alert: "#{@employee.full_name} is already clocked in."
      return
    end

    time_entry = @employee.time_entries.create!(
      clock_in_at: Time.current,
      break_minutes: 0,
      entry_method: "manual"
    )

    redirect_to time_clock_index_path, notice: "#{@employee.full_name} clocked in at #{time_entry.clock_in_at.strftime('%I:%M %p')}."
  end

  def clock_out
    @employee = Employee.find(params[:employee_id])
    time_entry = @employee.current_time_entry

    if time_entry.nil?
      redirect_to time_clock_index_path, alert: "#{@employee.full_name} is not currently clocked in."
      return
    end

    time_entry.update!(clock_out_at: Time.current)

    redirect_to time_clock_index_path, notice: "#{@employee.full_name} clocked out at #{time_entry.clock_out_at.strftime('%I:%M %p')}. Total: #{time_entry.net_hours} hours."
  end
end
