# frozen_string_literal: true

module RecordingStudioAdmin
  class Registry
    attr_reader :screens, :sections, :widgets, :resources, :links

    def initialize
      @screens = {}
      @sections = {}
      @widgets = {}
      @resources = {}
      @links = {}
    end

    def register_screen(klass)
      register(@screens, klass.key, klass)
      klass
    end

    def register_section(klass)
      register(@sections, klass.key, klass)
      klass
    end

    def register_widget(widget)
      register(@widgets, widget.key, widget)
      widget
    end

    def register_resource(klass)
      register(@resources, klass.key, klass)
      klass
    end

    # Re-registering a key replaces the previous link. Links are shortcuts, not
    # class definitions, so a reload should not raise RegistryConflict.
    def register_link(definition)
      @links[definition.key.to_s] = definition
      definition
    end

    def screen_for(key)
      @screens[key.to_s]
    end

    def section_for(key)
      @sections[key.to_s]
    end

    def widget_for(key)
      @widgets[key.to_s]
    end

    def resource_for(key)
      @resources[key.to_s]
    end

    def link_for(key)
      @links[key.to_s]
    end

    def clear!
      @screens.clear
      @sections.clear
      @widgets.clear
      @resources.clear
      @links.clear
    end

    private

    def register(store, key, value)
      normalized_key = key.to_s
      existing = store[normalized_key]
      return value if existing.equal?(value)
      return value if existing == value
      return store[normalized_key] = value if replaceable_reload?(existing, value)

      if existing
        raise RegistryConflict,
              "#{normalized_key.inspect} is already registered for #{definition_name(existing)}"
      end

      store[normalized_key] = value
    end

    def replaceable_reload?(existing, value)
      return false unless existing

      reloadable_definition?(existing, value) || reloadable_widget?(existing, value)
    end

    def reloadable_definition?(existing, value)
      return false unless existing.respond_to?(:name) && value.respond_to?(:name)
      return false if existing.name.blank? || value.name.blank?

      existing.name == value.name
    end

    def reloadable_widget?(existing, value)
      return false unless existing.is_a?(Widget) && value.is_a?(Widget)
      return false if existing.source_location.blank? || value.source_location.blank?

      existing.source_location == value.source_location
    end

    def definition_name(definition)
      return definition.name if definition.respond_to?(:name) && definition.name

      definition.class.name
    end
  end
end
