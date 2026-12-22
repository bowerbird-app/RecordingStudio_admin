# frozen_string_literal: true

module RecordingStudioAdmin
  module HomeWidgetsIdentity
    module_function

    def canonical(value)
      case value
      when Hash then canonical_hash(value)
      when Array then value.map { |item| canonical(item) }
      when Symbol then value.to_s
      else value
      end
    end

    def variant(value)
      text = value.to_s
      return if text.empty? || text == "__default__"

      text
    end

    def fingerprint(widget)
      {
        widget_key: read_key(widget),
        section_key: read(widget, :section_key),
        screen_key: read(widget, :screen_key),
        source: read(widget, :source),
        view_variant: read(widget, :view_variant),
        params: read(widget, :params) || {}
      }
    end

    def same?(left, right)
      left_print = fingerprint(left)
      right_print = fingerprint(right)
      same_fields?(left_print, right_print) && same_params?(left_print, right_print)
    end

    def same_fields?(left, right)
      %i[widget_key section_key screen_key source].all? { |field| left[field].to_s == right[field].to_s } &&
        variant(left[:view_variant]) == variant(right[:view_variant])
    end

    def same_params?(left, right)
      canonical(left[:params]) == canonical(right[:params])
    end

    def canonical_hash(value)
      value.each_with_object({}) do |(key, item), result|
        result[key.to_s] = canonical(item)
      end
    end

    def read_key(widget)
      return widget.widget_key if widget.respond_to?(:widget_key)

      read(widget, :key) || read(widget, :widget_key)
    end

    def read(widget, field)
      return widget[field] || widget[field.to_s] if widget.is_a?(Hash)
      return widget.public_send(field) if widget.respond_to?(field)

      nil
    end
  end
end
