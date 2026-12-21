# frozen_string_literal: true

require_relative "screen_export_token_helpers"

module RecordingStudioAdmin
  module ScreenExportHelpers
    extend ActiveSupport::Concern
    include RecordingStudioAdmin::ScreenExportTokenHelpers

    included do
      helper_method :recording_studio_admin_exportable_available?, :recording_studio_admin_export_authorized?,
                    :recording_studio_admin_export_token, :recording_studio_admin_token_export_available?,
                    :recording_studio_admin_exportable_exports_path
    end

    def recording_studio_admin_exportable_available?
      defined?(::RecordingStudioExportable::ExportsHelper)
    end

    # rubocop:disable Metrics/MethodLength
    def recording_studio_admin_export_authorized?(export_key, screen_key)
      return false unless recording_studio_admin_exportable_available?
      return false if export_key.blank? || screen_key.blank?

      context_recording = recording_studio_admin_context.access_recording
      actor = recording_studio_admin_context.current_actor
      return false unless context_recording && actor

      normalized_key = ::RecordingStudioExportable.configuration.normalize_key(export_key)
      allowed_keys = ::RecordingStudioExportable.configuration.export_keys_for(
        recording: context_recording,
        actor: actor,
        context: screen_key
      )
      allowed_keys.include?(normalized_key)
    rescue StandardError
      false
    end
    # rubocop:enable Metrics/MethodLength

    def recording_studio_admin_token_export_available?(screen_key)
      return false unless recording_studio_admin_exportable_available?
      return false if screen_key.blank?

      screen = RecordingStudioAdmin.registry.screen_for(screen_key)
      return false unless screen

      export_config = screen.export_config || screen_export_config_from_surface
      export_config.present?
    rescue StandardError
      false
    end

    def recording_studio_admin_exportable_exports_path
      return recording_studio_exportable.exports_path if respond_to?(:recording_studio_exportable)

      ::RecordingStudioExportable::Engine.routes.url_helpers.exports_path
    rescue NameError
      nil
    end
  end
end
