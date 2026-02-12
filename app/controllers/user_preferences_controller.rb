# frozen_string_literal: true

class UserPreferencesController < ApplicationController
  def update_nav_order
    current_user.nav_order = params[:order]

    respond_to do |format|
      format.json { render json: { success: true } }
    end
  end
end
