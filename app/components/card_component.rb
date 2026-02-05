# frozen_string_literal: true

class CardComponent < ViewComponent::Base
  renders_one :header
  renders_one :footer

  def initialize(title: nil, **options)
    @title = title
    @options = options
  end

  def call
    content_tag(:div, class: card_classes) do
      concat(render_header) if @title || header
      concat(content_tag(:div, content, class: "card-body"))
      concat(render_footer) if footer
    end
  end

  private

  def card_classes
    classes = [ "card" ]
    classes << @options[:class] if @options[:class]
    classes.join(" ")
  end

  def render_header
    content_tag(:div, class: "card-header") do
      header || content_tag(:h5, @title, class: "card-title mb-0")
    end
  end

  def render_footer
    content_tag(:div, footer, class: "card-footer")
  end
end
