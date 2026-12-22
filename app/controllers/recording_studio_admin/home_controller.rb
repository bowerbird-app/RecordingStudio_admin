# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeController < ApplicationController
    def show
      Authorization.authorize!(recording_studio_admin_context)
      @home_widgets = HomeWidgets.new(recording_studio_admin_context)
    end
  end
end
