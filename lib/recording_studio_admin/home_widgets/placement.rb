# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeWidgets
    class Placement
      def initialize(context)
        @context = context
      end

      def usage_index_for(widget)
        definition = owner_definition(widget)
        return unless definition

        matches = variant_matches(definition, widget)
        return matches.first&.last if matches.one?

        params_match(matches, widget) || matches.first&.last
      end

      def section_title(section_key)
        definition = RecordingStudioAdmin.section_for(section_key)
        title = definition&.title
        title = definition.evaluate(title, @context) if definition.respond_to?(:evaluate)
        title.presence || section_key.to_s.humanize
      end

      def linked?(widget)
        widget.source.to_sym == :linked_screen_widget
      end

      def owner_key(widget)
        linked?(widget) ? widget.screen_key : widget.section_key
      end

      private

      def owner_definition(widget)
        if linked?(widget)
          RecordingStudioAdmin.screen_for(widget.screen_key)
        else
          RecordingStudioAdmin.section_for(widget.section_key)
        end
      end

      def variant_matches(definition, widget)
        definition.widget_usages.each_with_index.select do |usage, _index|
          usage.key.to_s == widget.key.to_s &&
            HomeWidgetsIdentity.variant(usage.view_variant) == HomeWidgetsIdentity.variant(widget.view_variant)
        end
      end

      def params_match(matches, widget)
        found = matches.find do |usage, _index|
          !usage.params.respond_to?(:call) &&
            HomeWidgetsIdentity.canonical(usage.params || {}) == HomeWidgetsIdentity.canonical(widget.params || {})
        end
        found&.last
      end
    end
  end
end
