# frozen_string_literal: true

class PwaController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :verify_authenticity_token
  layout false

  def manifest
    render "pwa/manifest", formats: [ :json ], content_type: "application/manifest+json"
  end

  def service_worker
    # Return basic service worker for PWA
    render plain: "// Service Worker for Solstice Groundskeeper\n// Placeholder for future offline functionality\n", content_type: "application/javascript"
  end
end
