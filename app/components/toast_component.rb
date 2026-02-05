# frozen_string_literal: true

class ToastComponent < ViewComponent::Base
  def initialize(id:, title:, message:, variant: "primary")
    @id = id
    @title = title
    @message = message
    @variant = variant
  end

  def call
    content_tag(:div, class: "toast", id: @id, role: "alert", aria: { live: "assertive", atomic: "true" }) do
      content_tag(:div, class: "toast-header bg-#{@variant} text-white") do
        concat(content_tag(:strong, @title, class: "me-auto"))
        concat(content_tag(:button, type: "button", class: "btn-close btn-close-white", data: { bs_dismiss: "toast" }, aria: { label: "Close" }) { })
      end +
        content_tag(:div, @message, class: "toast-body")
    end
  end
end
