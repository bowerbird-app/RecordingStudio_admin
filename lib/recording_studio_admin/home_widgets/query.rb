# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeWidgets
    class Query
      POSITION_COLUMN = "recording_studio_orderable_position"
      TRASH_COLUMNS = %w[trash_root purge_at].freeze

      def initialize(context)
        @context = context
      end

      attr_reader :context

      def surface_key
        context.surface&.key.to_s
      end

      def admin_root
        context.root_recording || context.access_recording
      end

      def recordable_class
        RecordingStudioAdmin.configuration.home_widget_recordable.to_s.safe_constantize
      end

      def actor
        context.current_actor
      end

      def available
        @available ||= context.available_admin_widgets
      end

      def ready?
        root_ready? && position_column?
      end

      def trash_ready?
        TRASH_COLUMNS.all? { |name| recording_columns.include?(name) }
      end

      def saved_recordings
        return [] unless ready?

        admin_root.recording_studio_orderable_children.select { |child| surface_child?(child) }
      rescue RecordingStudio::CapabilityDisabled, ActiveRecord::StatementInvalid
        []
      end

      def trashed_recordings
        recording_scope.where.not(trashed_at: nil).includes(:recordable).to_a
      end

      def recording_for(id)
        saved_recordings.find { |recording| recording.id.to_s == id.to_s }
      end

      private

      def root_ready?
        root = admin_root
        root && recordable_class && root.respond_to?(:capability_enabled?) && root.capability_enabled?(:orderable)
      end

      def position_column?
        recording_columns.include?(POSITION_COLUMN)
      end

      def recording_columns
        RecordingStudio::Recording.column_names
      end

      def surface_child?(recording)
        recording.recordable_type == recordable_class.name &&
          recording.recordable&.surface_key.to_s == surface_key
      end

      def recording_scope
        RecordingStudio::Recording.unscoped.where(
          parent_recording_id: admin_root.id,
          recordable_type: recordable_class.name
        )
      end
    end
  end
end
