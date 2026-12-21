# frozen_string_literal: true

require_relative "../../helpers/recording_studio_admin/widget_rendering_helper"
require_relative "../../helpers/recording_studio_admin/screen_widget_carousel_helper"
require_relative "../../helpers/recording_studio_admin/geo_chart_helper"
require_relative "../../helpers/recording_studio_admin/page_nav_helper"
require_relative "screen_request_helpers"

module RecordingStudioAdmin
  class ApplicationController < ActionController::Base
    protect_from_forgery with: :exception

    if defined?(RecordingStudio::RootSwitchable::ControllerSupport)
      include RecordingStudio::RootSwitchable::ControllerSupport
    end
    include RecordingStudioAdmin::AdminActionAuditing
    include RecordingStudio::ControllerLayout
    include RecordingStudioAdmin::ScreenRequestHelpers

    # Only meaningful to a widget frame request, so they are dropped when redirecting to a page.
    FRAME_ONLY_QUERY_PARAMS = %w[widget_view_variant widget_usage_index widget_render_variant].freeze

    recording_studio_layout { RecordingStudioAdmin.configuration.layout_for(recording_studio_admin_surface) }

    helper RecordingStudioAdmin::WidgetRenderingHelper
    helper RecordingStudioAdmin::ScreenWidgetCarouselHelper
    helper RecordingStudioAdmin::GeoChartHelper
    helper RecordingStudioAdmin::PageNavHelper
    helper ::RecordingStudioExportable::ExportsHelper if defined?(::RecordingStudioExportable::ExportsHelper)

    rescue_from RecordingStudioAdmin::DefinitionNotFound, with: :render_not_found
    rescue_from RecordingStudioAdmin::AuthorizationFailed, with: :render_forbidden
    rescue_from RecordingStudioAdmin::ScopeLimitExceeded, with: :render_scope_limit

    before_action :authenticate_recording_studio_admin!
    before_action :set_recording_studio_admin_current_actor

    helper_method :recording_studio_admin_context, :recording_studio_admin_surface,
                  :recording_studio_admin_default_layout?

    # Resolver wins over a switched product root, including a nil return.
    # Unset keeps an ancestor method, then RootSwitchable.
    def current_root_recording
      resolver = RecordingStudioAdmin.configuration.current_root_recording_resolver_for(
        recording_studio_admin_surface
      )
      return resolver.call(recording_studio_admin_context) unless resolver.nil?
      return super if defined?(super)
      return ::RecordingStudio::RootSwitchable.current_root_recording if defined?(::RecordingStudio::RootSwitchable)

      nil
    end

    private

    def authenticate_recording_studio_admin!
      method_name = recording_studio_admin_surface.authentication_method ||
                    RecordingStudioAdmin.configuration.authentication_method
      return send(method_name) if method_name && respond_to?(method_name, true)

      head :unauthorized
    end

    def set_recording_studio_admin_current_actor
      return unless defined?(Current) && Current.respond_to?(:actor=)

      Current.actor = configured_current_actor
    end

    def recording_studio_admin_context
      @recording_studio_admin_context ||= RecordingStudioAdmin::Context.new(
        params: params.to_unsafe_h,
        current_actor: current_actor,
        controller: self,
        routes: self,
        view_context: view_context,
        surface: recording_studio_admin_surface
      )
    end

    def recording_studio_admin_surface
      @recording_studio_admin_surface ||= RecordingStudioAdmin.configuration.surface_for_request(request)
    end

    # Region and widget endpoints answer Turbo Frame fetches with a bare partial. Browsers set
    # Sec-Fetch-Dest to "document" when a URL is loaded as the whole page (typed, bookmarked,
    # refreshed, opened in a new tab), which would show that partial with no admin layout around
    # it, so those visits are sent to the page that owns the frame instead.
    def recording_studio_admin_page_visit?
      request.headers["Sec-Fetch-Dest"] == "document"
    end

    def redirect_to_recording_studio_admin_page(path)
      query = request.query_parameters.except(*FRAME_ONLY_QUERY_PARAMS).to_query

      redirect_to(query.present? ? "#{path}?#{query}" : path)
    end

    def current_actor
      return Current.actor if defined?(Current) && Current.respond_to?(:actor)

      configured_current_actor
    end

    def configured_current_actor
      method_name = recording_studio_admin_surface.current_actor_method ||
                    RecordingStudioAdmin.configuration.current_actor_method
      return send(method_name) if method_name && respond_to?(method_name, true)

      nil
    end

    def recording_studio_admin_default_layout?
      recording_studio_resolved_layout == RecordingStudio::DEFAULT_LAYOUT
    end

    def render_not_found
      head :not_found
    end

    def render_forbidden
      head :forbidden
    end

    def render_scope_limit(error)
      render plain: error.message, status: :unprocessable_entity
    end
  end
end
