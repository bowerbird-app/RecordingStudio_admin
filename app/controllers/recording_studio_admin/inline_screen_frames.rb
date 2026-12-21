# frozen_string_literal: true

module RecordingStudioAdmin
  module InlineScreenFrames
    FRAME_IDS = %w[screen-filters screen-chart screen-table screen-table-count].freeze

    private

    def recording_studio_admin_inline_frame_request?
      recording_studio_admin_inline_turbo_frame.present?
    end

    def recording_studio_admin_inline_turbo_frame
      frame = request.headers["Turbo-Frame"].presence
      frame ||= params[:turbo_frame].presence
      frame = frame.to_s
      frame if FRAME_IDS.include?(frame)
    end

    def render_recording_studio_admin_inline_frame
      case recording_studio_admin_inline_turbo_frame
      when "screen-filters" then render_recording_studio_admin_inline_filters
      when "screen-chart" then render_recording_studio_admin_inline_chart
      when "screen-table-count" then render_recording_studio_admin_inline_table_count
      else render_recording_studio_admin_inline_table
      end
    end

    def render_recording_studio_admin_inline_filters
      @screen = resolve_recording_studio_admin_inline_screen(
        resolve_summary: false,
        resolve_chart: false,
        resolve_table: false,
        resolve_widgets: false
      )
      render partial: "recording_studio_admin/screens/filters", locals: { screen: @screen }
    end

    def render_recording_studio_admin_inline_chart
      @screen = resolve_recording_studio_admin_inline_screen(
        resolve_summary: true,
        resolve_chart: true,
        resolve_table: false,
        resolve_widgets: false
      )
      render partial: "recording_studio_admin/screens/chart_frame", locals: { screen: @screen }
    end

    def render_recording_studio_admin_inline_table
      @screen = resolve_recording_studio_admin_inline_screen(
        resolve_summary: false,
        resolve_chart: false,
        resolve_table: true,
        resolve_table_count: false,
        resolve_widgets: false
      )
      render partial: "recording_studio_admin/screens/table_frame", locals: { screen: @screen }
    end

    def render_recording_studio_admin_inline_table_count
      @screen = resolve_recording_studio_admin_inline_screen(
        resolve_summary: false,
        resolve_chart: false,
        resolve_table: true,
        resolve_table_rows: false,
        resolve_table_count: true,
        resolve_widgets: false
      )
      render partial: "recording_studio_admin/screens/table_count", locals: { screen: @screen }
    end

    def resolve_recording_studio_admin_inline_page
      resolve_recording_studio_admin_inline_screen(
        resolve_summary: false,
        resolve_chart: false,
        resolve_table: true,
        resolve_table_rows: false,
        resolve_table_count: false,
        resolve_widgets: true
      )
    end

    def resolve_recording_studio_admin_inline_screen(**)
      RecordingStudioAdmin.resolve_screen(
        key: @recording_studio_admin_inline_screen_key,
        context: recording_studio_admin_context,
        require_enabled: false,
        **
      )
    end

    def render_recording_studio_admin_inline_not_found
      head :not_found
    end

    def render_recording_studio_admin_inline_forbidden
      head :forbidden
    end

    def render_recording_studio_admin_inline_scope_limit(error)
      render plain: error.message, status: :unprocessable_entity
    end
  end
end
