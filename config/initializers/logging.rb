# frozen_string_literal: true

# Enhanced Logging Configuration

if Rails.env.production?
  # Use JSON logging for easier parsing
  Rails.application.configure do
    config.log_formatter = proc do |severity, time, progname, msg|
      {
        timestamp: time.utc.iso8601,
        level: severity,
        progname: progname,
        message: msg,
        pid: Process.pid,
        env: Rails.env
      }.to_json + "\n"
    end
  end
end

# Log important business events
module BusinessLogger
  def self.log_job_completion(job)
    Rails.logger.info("JOB_COMPLETED: Job #{job.id} completed by #{job.employee&.full_name}")
  end

  def self.log_employee_clock_in(employee)
    Rails.logger.info("EMPLOYEE_CLOCK_IN: #{employee.full_name} (#{employee.employee_number})")
  end

  def self.log_employee_clock_out(employee)
    Rails.logger.info("EMPLOYEE_CLOCK_OUT: #{employee.full_name} (#{employee.employee_number})")
  end

  def self.log_safety_card_signed(safety_card, employee)
    Rails.logger.info("SAFETY_CARD_SIGNED: Card #{safety_card.id} signed by #{employee.full_name}")
  end
end
