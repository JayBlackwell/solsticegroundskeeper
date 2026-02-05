# frozen_string_literal: true

class TabsComponent < ViewComponent::Base
  def initialize(tabs:, active_tab: nil)
    @tabs = tabs
    @active_tab = active_tab || tabs.first[:id]
  end

  def call
    content_tag(:div) do
      concat(render_nav)
      concat(render_content)
    end
  end

  private

  def render_nav
    content_tag(:ul, class: "nav nav-tabs", role: "tablist") do
      @tabs.map.with_index do |tab, index|
        content_tag(:li, class: "nav-item", role: "presentation") do
          content_tag(:button, tab[:title],
                      class: "nav-link #{tab[:id] == @active_tab ? 'active' : ''}",
                      id: "#{tab[:id]}-tab",
                      data: { bs_toggle: "tab", bs_target: "##{tab[:id]}" },
                      type: "button",
                      role: "tab",
                      aria: { controls: tab[:id], selected: (tab[:id] == @active_tab).to_s })
        end
      end.join.html_safe
    end
  end

  def render_content
    content_tag(:div, class: "tab-content") do
      @tabs.map do |tab|
        content_tag(:div,
                    tab[:content],
                    class: "tab-pane fade #{tab[:id] == @active_tab ? 'show active' : ''}",
                    id: tab[:id],
                    role: "tabpanel",
                    aria: { labelledby: "#{tab[:id]}-tab" })
      end.join.html_safe
    end
  end
end
