# frozen_string_literal: true

class TableComponent < ViewComponent::Base
  def initialize(headers:, rows:, striped: true, hover: true, **options)
    @headers = headers
    @rows = rows
    @striped = striped
    @hover = hover
    @options = options
  end

  def call
    content_tag(:div, class: "table-responsive") do
      content_tag(:table, class: table_classes) do
        concat(render_thead)
        concat(render_tbody)
      end
    end
  end

  private

  def table_classes
    classes = [ "table" ]
    classes << "table-striped" if @striped
    classes << "table-hover" if @hover
    classes << @options[:class] if @options[:class]
    classes.join(" ")
  end

  def render_thead
    content_tag(:thead) do
      content_tag(:tr) do
        @headers.map { |header| content_tag(:th, header) }.join.html_safe
      end
    end
  end

  def render_tbody
    content_tag(:tbody) do
      @rows.map do |row|
        content_tag(:tr) do
          row.map { |cell| content_tag(:td, cell) }.join.html_safe
        end
      end.join.html_safe
    end
  end
end
