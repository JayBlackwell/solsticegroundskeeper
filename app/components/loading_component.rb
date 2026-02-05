# frozen_string_literal: true

class LoadingComponent < ViewComponent::Base
  def initialize(text: "Loading...", size: "md")
    @text = text
    @size = size
  end

  def call
    content_tag(:div, class: "text-center py-4") do
      concat(spinner)
      concat(content_tag(:p, @text, class: "mt-2 text-muted")) if @text
    end
  end

  private

  def spinner
    content_tag(:div, class: "spinner-border #{spinner_size_class}", role: "status") do
      content_tag(:span, "Loading...", class: "visually-hidden")
    end
  end

  def spinner_size_class
    case @size
    when "sm" then "spinner-border-sm"
    when "lg" then "spinner-border-lg"
    else ""
    end
  end
end
