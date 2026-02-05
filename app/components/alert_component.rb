# frozen_string_literal: true

class AlertComponent < ViewComponent::Base
  VARIANTS = %w[primary secondary success danger warning info light dark].freeze

  def initialize(message:, variant: "info", dismissible: false)
    @message = message
    @variant = VARIANTS.include?(variant) ? variant : "info"
    @dismissible = dismissible
  end

  def call
    content_tag(:div, class: alert_classes, role: "alert") do
      concat(@message)
      concat(dismiss_button) if @dismissible
    end
  end

  private

  def alert_classes
    classes = [ "alert", "alert-#{@variant}" ]
    classes << "alert-dismissible fade show" if @dismissible
    classes.join(" ")
  end

  def dismiss_button
    content_tag(:button, type: "button", class: "btn-close", data: { bs_dismiss: "alert" }, aria: { label: "Close" }) { }
  end
end
