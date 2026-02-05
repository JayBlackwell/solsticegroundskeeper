# frozen_string_literal: true

class FormComponent < ViewComponent::Base
  def initialize(model:, url:, method: :post)
    @model = model
    @url = url
    @method = method
  end

  def call
    form_with(model: @model, url: @url, method: @method, class: "needs-validation") do |f|
      content
    end
  end
end
