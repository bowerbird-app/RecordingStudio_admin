# frozen_string_literal: true

class LibraryStatsController < ApplicationController
  include RecordingStudioAdmin::InlineScreen

  def show
    return if recording_studio_admin_inline_screen(AdminScreens::WorkspaceStats)
  end
end
