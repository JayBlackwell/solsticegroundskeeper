# frozen_string_literal: true

class SidebarComponent < ViewComponent::Base
  def initialize(items:, current_path: nil)
    @items = items
    @current_path = current_path
  end

  def call
    content_tag(:div, class: "sidebar bg-light border-end", style: "min-height: 100vh; width: 250px;") do
      content_tag(:div, class: "list-group list-group-flush") do
        @items.map do |item|
          active = @current_path == item[:url]
          link_to(item_content(item), item[:url],
                  class: "list-group-item list-group-item-action #{active ? 'active' : ''}")
        end.join.html_safe
      end
    end
  end

  private

  def item_content(item)
    content = ""
    content += content_tag(:i, nil, class: "#{item[:icon]} me-2") if item[:icon]
    content += item[:text]
    content.html_safe
  end
end
