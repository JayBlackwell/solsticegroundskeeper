# frozen_string_literal: true

class BadgeComponent < ViewComponent::Base
  VARIANTS = %w[primary secondary success danger warning info light dark].freeze

  def initialize(text:, variant: "primary", pill: false)
    @text = text
    @variant = VARIANTS.include?(variant) ? variant : "primary"
    @pill = pill
  end

  def call
    content_tag(:span, @text, class: badge_classes)
  end

  private

  def badge_classes
    classes = [ "badge", "bg-#{@variant}" ]
    classes << "rounded-pill" if @pill
    classes.join(" ")
  end
end
