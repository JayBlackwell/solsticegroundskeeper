# frozen_string_literal: true

class EmptyStateComponent < ViewComponent::Base
  def initialize(title:, message: nil, icon: nil, action: nil)
    @title = title
    @message = message
    @icon = icon
    @action = action
  end

  def call
    content_tag(:div, class: "text-center py-5") do
      concat(content_tag(:div, @icon, class: "mb-3 text-muted display-4")) if @icon
      concat(content_tag(:h4, @title, class: "mb-2"))
      concat(content_tag(:p, @message, class: "text-muted")) if @message
      concat(@action) if @action
    end
  end
end
