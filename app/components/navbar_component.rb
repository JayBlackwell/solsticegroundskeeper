# frozen_string_literal: true

class NavbarComponent < ViewComponent::Base
  def initialize(brand:, items: [], current_user: nil)
    @brand = brand
    @items = items
    @current_user = current_user
  end

  def call
    content_tag(:nav, class: "navbar navbar-expand-lg navbar-dark", style: "background-color: #005279;") do
      content_tag(:div, class: "container-fluid") do
        concat(brand_link)
        concat(toggler_button)
        concat(navbar_collapse)
      end
    end
  end

  private

  def brand_link
    link_to(@brand, "/", class: "navbar-brand")
  end

  def toggler_button
    content_tag(:button, class: "navbar-toggler", type: "button", data: { bs_toggle: "collapse", bs_target: "#navbarNav" }, aria: { controls: "navbarNav", expanded: "false", label: "Toggle navigation" }) do
      content_tag(:span, nil, class: "navbar-toggler-icon")
    end
  end

  def navbar_collapse
    content_tag(:div, class: "collapse navbar-collapse", id: "navbarNav") do
      content_tag(:ul, class: "navbar-nav me-auto") do
        @items.map do |item|
          content_tag(:li, class: "nav-item") do
            link_to(item[:text], item[:url], class: "nav-link")
          end
        end.join.html_safe
      end +
        user_menu
    end
  end

  def user_menu
    return unless @current_user

    content_tag(:div, class: "d-flex") do
      content_tag(:span, @current_user.email, class: "navbar-text text-white me-3") +
        link_to("Sign Out", "/users/sign_out", method: :delete, class: "btn btn-outline-light btn-sm")
    end
  end
end
