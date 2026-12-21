# frozen_string_literal: true

module RecordingStudioAdmin
  module InlineScreenHelper
    def render_recording_studio_admin_screen(screen)
      render partial: "recording_studio_admin/screens/body", locals: { screen: screen }
    end
  end
end
