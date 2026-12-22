# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeWidgets
    class Store
      def initialize(query)
        @query = query
      end

      def add!(attributes)
        ensure_ready!
        widget = find_widget(attributes)
        raise UnknownWidget, "That widget is not available" unless widget

        restore_or_create(widget)
      end

      def move!(id:, position:)
        ensure_ready!
        recording = query.recording_for(id)
        raise UnknownUsage, "That widget is not on the home" unless recording

        query.admin_root.recording_studio_orderable_move!(
          recording,
          to_index: position.to_i - 1,
          actor: query.actor
        )
      end

      def remove!(id)
        ensure_ready!
        raise NotReady, "Trash columns are missing" unless query.trash_ready?

        recording = query.recording_for(id)
        raise UnknownUsage, "That widget is not on the home" unless recording

        HomeWidgetTrash.enable!(query.recordable_class)
        recording.recording_studio_trashable_trash!(actor: query.actor)
      end

      private

      attr_reader :query

      def ensure_ready!
        Authorization.authorize!(query.context, role: :edit)
        raise NotReady, "Orderable is not enabled" unless query.ready?
      end

      def find_widget(attributes)
        posted = attributes_for(attributes)
        matches = query.available.select { |widget| same_fields?(posted, widget) }
        return matches.first if matches.one?

        matches.find { |widget| HomeWidgetsIdentity.same?(posted, widget) }
      end

      def same_fields?(posted, widget)
        HomeWidgetsIdentity.same_fields?(
          HomeWidgetsIdentity.fingerprint(posted),
          HomeWidgetsIdentity.fingerprint(widget)
        )
      end

      def attributes_for(attributes)
        source = attributes.respond_to?(:to_h) ? attributes.to_h : attributes
        source.to_h.transform_keys(&:to_sym)
      end

      def restore_or_create(widget)
        existing = kept_match(widget)
        return existing if existing

        restored = restore_match(widget)
        return restored if restored

        create_widget(widget)
      end

      def kept_match(widget)
        query.saved_recordings.find { |recording| HomeWidgetsIdentity.same?(recording.recordable, widget) }
      end

      def restore_match(widget)
        recording = trashed_match(widget)
        return unless recording

        HomeWidgetTrash.enable!(query.recordable_class)
        recording.recording_studio_trashable_restore!(actor: query.actor)
        query.admin_root.recording_studio_orderable_append!(recording, actor: query.actor)
        recording
      end

      def trashed_match(widget)
        query.trashed_recordings.find do |recording|
          recording.recordable&.surface_key.to_s == query.surface_key &&
            HomeWidgetsIdentity.same?(recording.recordable, widget)
        end
      end

      def create_widget(widget)
        recordable = query.recordable_class.create!(recordable_attributes(widget))
        recording = record_child(recordable)
        query.admin_root.recording_studio_orderable_append!(recording, actor: query.actor)
        recording
      end

      def record_child(recordable)
        RecordingStudio.record!(
          action: "created",
          recordable: recordable,
          root_recording: query.admin_root,
          parent_recording: query.admin_root,
          actor: query.actor
        ).recording
      end

      def recordable_attributes(widget)
        {
          surface_key: query.surface_key,
          widget_key: widget.key.to_s,
          section_key: widget.section_key.to_s,
          screen_key: widget.screen_key&.to_s,
          source: widget.source.to_s,
          view_variant: HomeWidgetsIdentity.variant(widget.view_variant),
          params: HomeWidgetsIdentity.canonical(widget.params || {})
        }
      end
    end
  end
end
