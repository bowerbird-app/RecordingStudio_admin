# frozen_string_literal: true

module RecordingStudioAdmin
  class AsyncWidgetConfiguration
    attr_accessor :enabled, :max_concurrent_requests, :retry_count

    def initialize
      @enabled = true
      @max_concurrent_requests = 4
      @retry_count = 1
    end

    def merge!(hash)
      return unless hash.respond_to?(:each)

      hash.each do |key, value|
        setter = "#{key}="
        public_send(setter, value) if respond_to?(setter)
      end
    end
  end

  class Configuration
    DEFAULT_SURFACE_KEY = "default"

    attr_accessor :authentication_method, :current_actor_method, :access_recording_method,
                  :access_recording_resolver, :admin_sections_resolver,
                  :current_root_recording_resolver, :admin_action_auditor, :audit_filtered_attributes,
                  :required_access_role,
                  :default_mount_path, :max_page, :max_scoped_recordings, :within_search_threshold,
                  :logs_retention, :audit_log_model,
                  :home_widget_recordable, :default_home_widgets
    attr_reader :surfaces, :async_widgets, :layout

    def initialize
      @default_mount_path = "/admin"
      @layout = nil
      @authentication_method = :authenticate_user!
      @current_actor_method = :current_user
      @access_recording_method = :recording_studio_admin_access_recording
      @access_recording_resolver = nil
      @admin_sections_resolver = nil
      @current_root_recording_resolver = nil
      @admin_action_auditor = nil
      @audit_filtered_attributes = []
      @required_access_role = :view
      @max_page = 1_000
      @max_scoped_recordings = 5_000
      @within_search_threshold = 20
      @surfaces = {}
      @async_widgets = AsyncWidgetConfiguration.new
      assign_logs_defaults
    end

    def merge!(hash)
      return unless hash.respond_to?(:each)

      hash.each do |key, value|
        if key.to_s == "surfaces"
          merge_surfaces!(value)
          next
        end

        if key.to_s == "async_widgets"
          async_widgets.merge!(value)
          next
        end

        setter = "#{key}="
        public_send(setter, value) if respond_to?(setter)
      end
    end

    def layout=(value)
      @layout = RecordingStudio::Layout.accept(value)
    end

    # Surface resolver when set. Otherwise the gem resolver, which may itself be nil.
    # A configured callable is used even when it returns nil.
    def current_root_recording_resolver_for(surface)
      surface_resolver = surface&.current_root_recording_resolver
      return surface_resolver unless surface_resolver.nil?

      current_root_recording_resolver
    end

    # Surface layout when set. Otherwise the gem layout, which may itself be nil.
    def layout_for(surface)
      surface_layout = surface&.layout
      return surface_layout unless surface_layout.nil?

      layout
    end

    def surface(key, **attributes)
      configured_surface = @surfaces[key.to_s] ||= Surface.new(key)
      configured_surface.merge!(attributes) if attributes.any?
      yield configured_surface if block_given?
      configured_surface
    end

    def surface_for(key)
      @surfaces[key.to_s] || default_surface
    end

    def surface_for_request(request)
      matching_surface = @surfaces.values
                                  .select { |configured_surface| configured_surface.matches_request?(request) }
                                  .max_by { |configured_surface| configured_surface.path.to_s.length }
      matching_surface || default_surface
    end

    def default_surface
      Surface.new(
        DEFAULT_SURFACE_KEY,
        path: default_mount_path,
        authentication_method: authentication_method,
        current_actor_method: current_actor_method,
        access_recording_method: access_recording_method,
        access_recording_resolver: access_recording_resolver,
        current_root_recording_resolver: current_root_recording_resolver,
        layout: layout
      )
    end

    private

    def assign_logs_defaults
      @logs_retention = :indefinite
      @audit_log_model = "AdminAuditLog"
      @home_widget_recordable = "AdminHomeWidget"
      @default_home_widgets = []
    end

    def merge_surfaces!(value)
      return unless value.respond_to?(:each)

      value.each do |key, attributes|
        symbolized_attributes = attributes.to_h.transform_keys(&:to_sym)
        surface(key, **symbolized_attributes)
      end
    end
  end
end
