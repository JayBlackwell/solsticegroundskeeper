# frozen_string_literal: true

class ModalComponent < ViewComponent::Base
  renders_one :header
  renders_one :footer

  def initialize(id:, title: nil, size: "md")
    @id = id
    @title = title
    @size = size
  end

  def call
    content_tag(:div, class: "modal fade", id: @id, tabindex: "-1", aria: { labelledby: "#{@id}Label", hidden: "true" }) do
      content_tag(:div, class: "modal-dialog #{modal_size_class}") do
        content_tag(:div, class: "modal-content") do
          concat(render_header)
          concat(content_tag(:div, content, class: "modal-body"))
          concat(render_footer) if footer
        end
      end
    end
  end

  private

  def modal_size_class
    case @size
    when "sm" then "modal-sm"
    when "lg" then "modal-lg"
    when "xl" then "modal-xl"
    else ""
    end
  end

  def render_header
    content_tag(:div, class: "modal-header") do
      if header
        header
      else
        concat(content_tag(:h5, @title, class: "modal-title", id: "#{@id}Label"))
        concat(content_tag(:button, type: "button", class: "btn-close", data: { bs_dismiss: "modal" }, aria: { label: "Close" }) { })
      end
    end
  end

  def render_footer
    content_tag(:div, footer, class: "modal-footer")
  end
end
