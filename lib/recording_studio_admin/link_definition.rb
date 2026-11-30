# frozen_string_literal: true

module RecordingStudioAdmin
  # A host- or gem-registered shortcut on the admin home.
  #
  # visible_if only decides whether the link is listed. It does not authorize
  # the page that path opens. Engine pages still require an authorized admin.
  class LinkDefinition
    attr_reader :key, :label, :path, :icon, :description, :group, :visible_if

    def initialize(key:, label:, path:, icon: nil, description: nil, group: nil, visible_if: nil)
      @key = normalize_key(key)
      @label = require_text(label, "label")
      @path = require_path(path)
      @icon = optional_icon(icon)
      @description = optional_text(description, "description")
      @group = optional_text(group, "group")
      @visible_if = require_visible_if(visible_if)
    end

    def visible?(context)
      return true if visible_if.nil?

      visible_if.call(context)
    end

    def resolve_url(context)
      raw = path.respond_to?(:call) ? Callable.resolve(path, context) : path
      UrlSafety.safe_href(raw, allow_external: true)
    end

    private

    def normalize_key(value)
      raise InvalidDefinition, "link key must be a String or Symbol" unless value.is_a?(String) || value.is_a?(Symbol)

      normalized = value.to_s.strip
      raise InvalidDefinition, "link key can't be blank" if normalized.empty?

      normalized
    end

    def require_text(value, name)
      raise InvalidDefinition, "link #{name} must be a String" unless value.is_a?(String)

      stripped = value.strip
      raise InvalidDefinition, "link #{name} can't be blank" if stripped.empty?

      stripped
    end

    def optional_text(value, name)
      return if value.nil?

      require_text(value, name)
    end

    def optional_icon(value)
      return if value.nil?
      raise InvalidDefinition, "link icon must be a String or Symbol" unless value.is_a?(String) || value.is_a?(Symbol)

      normalized = value.to_s.strip
      raise InvalidDefinition, "link icon can't be blank" if normalized.empty?

      normalized.to_sym
    end

    def require_path(value)
      if value.is_a?(String)
        stripped = value.strip
        raise InvalidDefinition, "link path can't be blank" if stripped.empty?

        return stripped
      end
      return value if value.respond_to?(:call)

      raise InvalidDefinition, "link path must be a String or a lambda"
    end

    def require_visible_if(value)
      return if value.nil?
      return value if value.respond_to?(:call)

      raise InvalidDefinition, "link visible_if must be a lambda"
    end
  end
end
