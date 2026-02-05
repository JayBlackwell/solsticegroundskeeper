# frozen_string_literal: true

class DropdownComponent < ViewComponent::Base
  def initialize(label:, items:, variant: "secondary")
    @label = label
    @items = items
    @variant = variant
  end

  def call
    content_tag(:div, class: "dropdown") do
      concat(dropdown_button)
      concat(dropdown_menu)
    end
  end

  private

  def dropdown_button
    content_tag(:button, class: "btn btn-#{@variant} dropdown-toggle", type: "button", data: { bs_toggle: "dropdown" }, aria: { expanded: "false" }) do
      @label
    end
  end

  def dropdown_menu
    content_tag(:ul, class: "dropdown-menu") do
      @items.map do |item|
        content_tag(:li) do
          if item[:divider]
            content_tag(:hr, nil, class: "dropdown-divider")
          else
            link_to(item[:text], item[:url], class: "dropdown-item")
          end
        end
      end.join.html_safe
    end
  end
end
