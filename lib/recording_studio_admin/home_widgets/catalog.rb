# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeWidgets
    class Catalog
      def initialize(query)
        @query = query
      end

      def renderables
        return default_renderables if saved.empty?

        saved.filter_map { |entry| renderable_for(entry.fetch(:available)) }
      end

      def saved
        @saved ||= matched_saved
      end

      def picker_groups
        query.available.group_by { |widget| widget.section_key.to_s }.map do |section_key, widgets|
          { title: placement.section_title(section_key), widgets: widgets }
        end
      end

      def added?(widget)
        saved.any? { |entry| HomeWidgetsIdentity.same?(entry.fetch(:recordable), widget) }
      end

      private

      attr_reader :query

      def matched_saved
        query.saved_recordings.filter_map do |recording|
          available = match_available(recording.recordable)
          next unless available

          { recording: recording, recordable: recording.recordable, available: available }
        end
      end

      def default_renderables
        Array(RecordingStudioAdmin.configuration.default_home_widgets).filter_map do |entry|
          available = query.available.find { |widget| HomeWidgetsIdentity.same?(entry, widget) }
          renderable_for(available) if available
        end
      end

      def match_available(recordable)
        query.available.find { |widget| HomeWidgetsIdentity.same?(recordable, widget) }
      end

      def renderable_for(widget)
        resolved = resolve_widget(widget)
        return unless resolved

        Rendered.new(
          widget: resolved,
          parent: parent_for(widget),
          parent_key: parent_key_for(widget),
          available: widget
        )
      rescue DefinitionNotFound
        nil
      end

      def resolve_widget(widget)
        resolver_for(widget).resolve_widget(
          key: placement.owner_key(widget),
          widget_key: widget.key,
          context: query.context,
          view_variant: widget.view_variant.presence || "__default__",
          usage_index: placement.usage_index_for(widget)
        )
      end

      def resolver_for(widget)
        placement.linked?(widget) ? Resolvers::ScreenResolver : Resolvers::SectionResolver
      end

      def parent_for(widget)
        placement.linked?(widget) ? :screen : :section
      end

      def parent_key_for(widget)
        placement.owner_key(widget)
      end

      def placement
        @placement ||= Placement.new(query.context)
      end
    end
  end
end
