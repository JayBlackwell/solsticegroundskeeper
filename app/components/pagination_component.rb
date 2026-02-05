# frozen_string_literal: true

class PaginationComponent < ViewComponent::Base
  def initialize(collection:)
    @collection = collection
  end

  def call
    return unless @collection.total_pages > 1

    content_tag(:nav, aria: { label: "Page navigation" }) do
      content_tag(:ul, class: "pagination justify-content-center") do
        concat(previous_link)
        concat(page_links)
        concat(next_link)
      end
    end
  end

  private

  def previous_link
    content_tag(:li, class: "page-item #{@collection.first_page? ? 'disabled' : ''}") do
      link_to("Previous", url_for(page: @collection.prev_page), class: "page-link")
    end
  end

  def next_link
    content_tag(:li, class: "page-item #{@collection.last_page? ? 'disabled' : ''}") do
      link_to("Next", url_for(page: @collection.next_page), class: "page-link")
    end
  end

  def page_links
    (1..@collection.total_pages).map do |page|
      content_tag(:li, class: "page-item #{@collection.current_page == page ? 'active' : ''}") do
        link_to(page, url_for(page: page), class: "page-link")
      end
    end.join.html_safe
  end
end
