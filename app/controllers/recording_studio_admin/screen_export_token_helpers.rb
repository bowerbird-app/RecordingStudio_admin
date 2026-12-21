# frozen_string_literal: true

module RecordingStudioAdmin
  module ScreenExportTokenHelpers
    # rubocop:disable Metrics/MethodLength, Metrics/PerceivedComplexity, Metrics/AbcSize, Metrics/CyclomaticComplexity
    def recording_studio_admin_export_token(screen_key:, columns:, filters:)
      return nil unless recording_studio_admin_token_export_available?(screen_key)

      screen = RecordingStudioAdmin.registry.screen_for(screen_key)
      return nil unless screen

      export_config = screen.export_config || screen_export_config_from_surface
      return nil unless export_config

      context = recording_studio_admin_context
      return nil unless context&.access_recording && context.current_actor

      required_role = export_config[:required_role] || :view
      return nil unless authorized_for_export_token?(context, required_role)

      relation = context.query_result&.relation
      export_params = context.params.to_h.deep_stringify_keys.merge(
        (filters || {}).to_h.deep_stringify_keys
      ).except("page", "columns", "columns_present", "anchor_url")
      trusted_columns = trusted_export_columns_for(screen, columns, context)
      token = ::RecordingStudioExportable.issue_trusted_token(
        context_recording: context.access_recording,
        actor: context.current_actor,
        source: "recording_studio_admin",
        screen_identifier: screen_key,
        columns: trusted_columns,
        row_resolver: -> { relation || resolve_export_relation(screen_key, export_params, context) },
        ttl: 5.minutes
      )
      token.id if token.respond_to?(:id)
    rescue NameError, ::RecordingStudioExportable::Error
      nil
    end
    # rubocop:enable Metrics/MethodLength, Metrics/PerceivedComplexity, Metrics/AbcSize, Metrics/CyclomaticComplexity

    private

    def screen_export_config_from_surface
      surface = recording_studio_admin_surface
      return unless surface&.allow_export_default_role

      { required_role: surface.allow_export_default_role.to_sym }
    end

    def authorized_for_export_token?(context, required_role)
      ::RecordingStudioAccessible.authorized?(
        actor: context.current_actor,
        recording: context.access_recording,
        role: required_role
      )
    rescue StandardError
      false
    end

    def trusted_export_columns_for(screen, column_keys, export_context)
      columns_by_key = screen.table_value.columns.index_by { |column| column.key.to_s }
      Array(column_keys).map(&:to_s).filter_map do |key|
        column = columns_by_key[key]
        next unless column

        {
          key: column.key,
          label: column.title,
          value: ->(row) { column.cell(row, export_context) }
        }
      end
    end

    # rubocop:disable Metrics/MethodLength
    def resolve_export_relation(screen_key, export_params, export_context)
      context = RecordingStudioAdmin::Context.new(
        params: export_params,
        current_actor: export_context.current_actor,
        controller: export_context.controller,
        routes: export_context.routes,
        surface: export_context.surface
      )
      RecordingStudioAdmin.resolve_screen(
        key: screen_key,
        context: context,
        resolve_widgets: false,
        resolve_summary: false,
        resolve_chart: false,
        resolve_table: false
      )
      context.query_result&.relation
    end
    # rubocop:enable Metrics/MethodLength
  end
end
