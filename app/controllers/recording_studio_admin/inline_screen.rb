# frozen_string_literal: true

require_relative "../../helpers/recording_studio_admin/widget_rendering_helper"
require_relative "../../helpers/recording_studio_admin/screen_widget_carousel_helper"
require_relative "../../helpers/recording_studio_admin/geo_chart_helper"
require_relative "../../helpers/recording_studio_admin/inline_screen_helper"
require_relative "screen_request_helpers"
require_relative "inline_screen_frames"

module RecordingStudioAdmin
  module InlineScreen
    extend ActiveSupport::Concern
    include RecordingStudioAdmin::ScreenRequestHelpers
    include RecordingStudioAdmin::InlineScreenFrames

    included do
      helper RecordingStudioAdmin::WidgetRenderingHelper
      helper RecordingStudioAdmin::ScreenWidgetCarouselHelper
      helper RecordingStudioAdmin::GeoChartHelper
      helper RecordingStudioAdmin::InlineScreenHelper
      helper ::RecordingStudioExportable::ExportsHelper if defined?(::RecordingStudioExportable::ExportsHelper)

      helper_method :recording_studio_admin_context, :recording_studio_admin_surface

      rescue_from RecordingStudioAdmin::DefinitionNotFound, with: :render_recording_studio_admin_inline_not_found
      rescue_from RecordingStudioAdmin::AuthorizationFailed, with: :render_recording_studio_admin_inline_forbidden
      rescue_from RecordingStudioAdmin::ScopeLimitExceeded, with: :render_recording_studio_admin_inline_scope_limit
    end

    def recording_studio_admin_inline_screen?
      true
    end

    def recording_studio_admin_inline_screen(screen, actor: nil, access_recording: nil)
      assign_recording_studio_admin_inline_screen(screen, actor: actor, access_recording: access_recording)
      if recording_studio_admin_inline_frame_request?
        render_recording_studio_admin_inline_frame
        return :frame
      end

      @screen = resolve_recording_studio_admin_inline_page
      nil
    end

    def recording_studio_admin_context
      @recording_studio_admin_context ||= RecordingStudioAdmin::Context.new(
        params: params.to_unsafe_h,
        current_actor: recording_studio_admin_inline_actor,
        controller: self,
        routes: self,
        view_context: view_context,
        surface: recording_studio_admin_surface
      )
    end

    def recording_studio_admin_surface
      @recording_studio_admin_surface ||= begin
        surface = RecordingStudioAdmin::Surface.new("inline")
        surface.access_recording_resolver = lambda { |_context|
          recording_studio_admin_inline_access_recording
        }
        surface.current_actor_method = RecordingStudioAdmin.configuration.current_actor_method
        surface
      end
    end

    private

    def assign_recording_studio_admin_inline_screen(screen, actor:, access_recording:)
      @recording_studio_admin_inline_actor = actor unless actor.nil?
      @recording_studio_admin_inline_access_recording = access_recording unless access_recording.nil?
      @recording_studio_admin_inline_screen_key = recording_studio_admin_inline_screen_key(screen)
    end

    def recording_studio_admin_inline_screen_key(screen)
      case screen
      when String, Symbol
        screen.to_s
      when Class
        key = screen.key if screen.respond_to?(:key)
        raise ArgumentError, "Screen class #{screen} does not define key" if key.blank?

        key.to_s
      else
        raise ArgumentError, "expected a screen class or registered key, got #{screen.class}"
      end
    end

    def recording_studio_admin_inline_actor
      return @recording_studio_admin_inline_actor unless @recording_studio_admin_inline_actor.nil?
      return Current.actor if defined?(Current) && Current.respond_to?(:actor)

      method_name = RecordingStudioAdmin.configuration.current_actor_method
      send(method_name) if method_name && respond_to?(method_name, true)
    end

    def recording_studio_admin_inline_access_recording
      return @recording_studio_admin_inline_access_recording unless @recording_studio_admin_inline_access_recording.nil?
      return current_root_recording if respond_to?(:current_root_recording, true)
      return recording_studio_admin_access_recording if respond_to?(:recording_studio_admin_access_recording, true)

      nil
    end
  end
end
