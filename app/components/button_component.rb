# frozen_string_literal: true

class ButtonComponent < ViewComponent::Base
  VARIANTS = %w[primary secondary success danger warning info light dark].freeze
  SIZES = %w[sm md lg].freeze

  def initialize(text:, variant: "primary", size: "md", type: "button", **options)
    @text = text
    @variant = VARIANTS.include?(variant) ? variant : "primary"
    @size = SIZES.include?(size) ? size : "md"
    @type = type
    @options = options
  end

  def call
    content_tag(:button, @text, class: button_classes, type: @type, **@options)
  end

  private

  def button_classes
    classes = [ "btn", "btn-#{@variant}" ]
    classes << "btn-#{@size}" unless @size == "md"
    classes << @options[:class] if @options[:class]
    classes.join(" ")
  end
end
