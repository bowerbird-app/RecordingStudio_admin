# frozen_string_literal: true

module RecordingStudioAdmin
  module Widgets
    class Presenter
      SUPPORTED_CHART_TYPES = %i[line column bar area donut pie radar gauge geochart].freeze
      FULL_CARD_HEIGHT_CLASS = "h-[26rem]"
      FULL_CHART_HEIGHT = 200
      FULL_LIST_LIMIT = 5
      X_TICK_AMOUNT = 6
      COUNT_TICK_AMOUNTS = (4..6)
      NICE_COUNT_FRACTIONS = [1, 2, 2.5, 5, 10].freeze
      MAX_HOUR_TICKS = 10
      HOUR_STEPS = [6, 12, 24, 48, 72, 168].freeze
      CATEGORY_REPEAT_MARK = "\u200b"
      HOUR_WITH_DAY = /\A(?<day>[A-Za-z]{3,} \d{1,2}) (?<clock>\d{1,2}(?:am|pm))\z/
      HOUR_CLOCK = /\A(?<clock>\d{1,2}(?:am|pm))\z/
      CHART_TYPE_ALIASES = {
        geo: :geochart
      }.freeze
      INTEGER_TICK_CHART_TYPES = %i[line column bar stacked_column stacked_bar area radar].freeze
      HORIZONTAL_VALUE_CHARTS = %i[bar stacked_bar].freeze

      def self.renderable_chart_type(type, default: :line)
        normalized = (type || default).to_s.downcase.to_sym
        normalized = CHART_TYPE_ALIASES.fetch(normalized, normalized)
        return normalized if SUPPORTED_CHART_TYPES.include?(normalized)

        :bar
      end

      def self.integer_ticks?(type, series: nil, default: :line, chart_options: nil)
        options = chart_options || {}
        return false if options[:integer_ticks] == false || options["integer_ticks"] == false
        return false unless INTEGER_TICK_CHART_TYPES.include?(renderable_chart_type(type, default: default))

        integer_y_values?(series)
      end

      def self.compact_ticks?(type, series: nil, default: :line, chart_options: nil)
        integer_ticks?(type, series: series, default: default, chart_options: chart_options)
      end

      def self.marker_options_for_sparse_line(type, series)
        chart_type = renderable_chart_type(type, default: :line)
        return {} unless %i[line area].include?(chart_type)
        return {} unless sparse_line_series?(series)

        { markers: { size: 5 } }
      end

      def self.plot_series(series, type: nil)
        prepared = bucketed_series(series, type)
        case prepared
        when Hash
          plot_series_entry(prepared)
        when Array
          prepared.map { |entry| entry.is_a?(Hash) ? plot_series_entry(entry) : entry }
        else
          prepared
        end
      end

      def self.readable_axis_options(type, series, compact: false)
        return {} if compact
        return horizontal_axis_options(type, series) if category_chart?(type, series) && horizontal_value_axis?(type)
        return { yaxis: count_yaxis(series) } if blank_count_axis?(type, series)
        return {} unless category_chart?(type, series)

        options = { xaxis: category_xaxis(series) }
        return options unless integer_ticks?(type, series: series)

        options.merge(yaxis: count_yaxis(series))
      end

      def self.chart_render_options(type, series, chart_options: nil)
        hidden_grid
          .deep_merge(marker_options_for_sparse_line(type, series))
          .deep_merge(readable_axis_options(type, series))
          .deep_merge(chart_options || {})
      end

      def self.hidden_grid
        { grid: { show: false } }
      end

      def self.bucketed_series(series, type)
        return series unless horizontal_value_axis?(type)

        HorizontalBarBuckets.group(series)
      end
      private_class_method :bucketed_series

      def self.horizontal_axis_options(type, series)
        counts = count_axis_for(type, series)
        options = {
          yaxis: horizontal_category_axis(series, step_size: counts&.fetch(:stepSize))
        }.merge(hidden_grid)
        return options unless counts

        options.merge(xaxis: counts, chart: { animations: { enabled: false } })
      end
      private_class_method :horizontal_axis_options

      def self.count_axis_for(type, series)
        return unless integer_ticks?(type, series: series)

        count_yaxis(series)
      end
      private_class_method :count_axis_for

      def self.horizontal_value_axis?(type)
        HORIZONTAL_VALUE_CHARTS.include?(renderable_chart_type(type, default: :line))
      end
      private_class_method :horizontal_value_axis?

      def self.horizontal_category_axis(series, step_size: nil)
        axis = legible_category_axis(series)
        return axis unless step_size

        axis.merge(stepSize: step_size)
      end
      private_class_method :horizontal_category_axis

      def self.legible_category_axis(series)
        return category_xaxis(series) if category_labels(series).size > HorizontalBarBuckets::MAX_ROWS

        {
          type: "category",
          labels: {
            hideOverlappingLabels: false,
            rotate: 0
          }
        }
      end
      private_class_method :legible_category_axis

      def self.plot_series_entry(entry)
        data_key = if entry.key?(:data)
                     :data
                   elsif entry.key?("data")
                     "data"
                   end
        return entry unless data_key

        points = entry[data_key]
        return entry unless points.is_a?(Array)

        entry.merge(data_key => distinct_category_points(points))
      end
      private_class_method :plot_series_entry

      def self.distinct_category_points(points)
        seen = Hash.new(0)

        points.map do |point|
          key = category_key(point)
          label = key && point[key]
          next point unless label.is_a?(String)

          occurrence = seen[label]
          seen[label] += 1
          next point if occurrence.zero?

          point.merge(key => "#{label}#{CATEGORY_REPEAT_MARK * occurrence}")
        end
      end
      private_class_method :distinct_category_points

      def self.category_key(point)
        return unless point.is_a?(Hash)
        return :x if point.key?(:x)
        return "x" if point.key?("x")

        nil
      end
      private_class_method :category_key

      def self.category_xaxis(series)
        hour_labels = hour_axis_labels(category_labels(series))
        if hour_labels
          return {
            type: "category",
            overwriteCategories: hour_labels,
            labels: {
              hideOverlappingLabels: false,
              rotate: 0
            }
          }
        end

        {
          type: "category",
          tickAmount: X_TICK_AMOUNT,
          labels: {
            hideOverlappingLabels: true,
            rotate: 0
          }
        }
      end
      private_class_method :category_xaxis

      def self.category_labels(series)
        entry = series_entries(series).find { |item| item.is_a?(Hash) }
        return [] unless entry

        Array(entry[:data] || entry["data"]).filter_map do |point|
          next unless point.is_a?(Hash)

          point[:x] || point["x"]
        end
      end
      private_class_method :category_labels

      def self.hour_axis_labels(labels)
        parsed = parse_hour_series(labels)
        return if parsed.nil? || parsed.size <= X_TICK_AMOUNT

        indexes = visible_hour_indexes(parsed)
        previous_day = nil
        parsed.each_index.map do |index|
          next "" unless indexes.include?(index)

          item = parsed[index]
          text = item[:day] == previous_day ? item[:clock] : item[:with_day]
          previous_day = item[:day]
          text
        end
      end
      private_class_method :hour_axis_labels

      def self.parse_hour_series(labels)
        day = nil
        labels.map do |label|
          parsed = parse_hour_point(label, day)
          break unless parsed

          day = parsed[:day]
          parsed
        end
      end
      private_class_method :parse_hour_series

      def self.parse_hour_point(label, day)
        text = label.to_s.delete(CATEGORY_REPEAT_MARK)
        match = text.match(HOUR_WITH_DAY) || text.match(HOUR_CLOCK)
        return unless match

        day = match[:day] if match.names.include?("day") && match[:day]
        return unless day

        clock = match[:clock]
        { day: day, clock: clock, hour24: hour24(clock), with_day: "#{day} #{clock}" }
      end
      private_class_method :parse_hour_point

      def self.hour24(clock)
        number = clock.to_i
        return 0 if number == 12 && clock.end_with?("am")
        return 12 if number == 12 && clock.end_with?("pm")
        return number + 12 if clock.end_with?("pm")

        number
      end
      private_class_method :hour24

      def self.visible_hour_indexes(parsed)
        hours = parsed.map { |item| item[:hour24] }
        step = hour_step(hours)
        indexes = hours.each_index.select { |index| (hours[index] % step).zero? }
        indexes.empty? ? [0] : indexes
      end
      private_class_method :visible_hour_indexes

      def self.hour_step(hours)
        match = HOUR_STEPS.find { |candidate| round_hour_count(hours, candidate).between?(1, MAX_HOUR_TICKS) }
        match || HOUR_STEPS.last
      end
      private_class_method :hour_step

      def self.round_hour_count(hours, step)
        hours.count { |hour| (hour % step).zero? }
      end
      private_class_method :round_hour_count

      def self.category_chart?(type, series)
        return false unless %i[line column bar area].include?(renderable_chart_type(type, default: :line))

        series_entries(series).any? { |entry| string_category_entry?(entry) }
      end
      private_class_method :category_chart?

      def self.string_category_entry?(entry)
        return false unless entry.is_a?(Hash)

        Array(entry[:data] || entry["data"]).any? { |point| string_category_point?(point) }
      end
      private_class_method :string_category_entry?

      def self.string_category_point?(point)
        point.is_a?(Hash) && (point[:x] || point["x"]).is_a?(String)
      end
      private_class_method :string_category_point?

      def self.count_yaxis(series)
        peak = plotted_y_values(series).grep(Integer).max || 0
        peak = 0 if peak.negative?
        step, tick_amount = tight_count_scale(peak)

        {
          min: 0,
          max: step * tick_amount,
          tickAmount: tick_amount,
          stepSize: step,
          decimalsInFloat: 0,
          forceNiceScale: false
        }
      end
      private_class_method :count_yaxis

      def self.tight_count_scale(peak)
        COUNT_TICK_AMOUNTS
          .map { |tick_amount| count_scale_for(peak, tick_amount) }
          .min_by { |step, tick_amount, axis_max| [axis_max, tick_amount, step] }
          .first(2)
      end
      private_class_method :tight_count_scale

      def self.count_scale_for(peak, tick_amount)
        step = nice_count_step(peak.to_f / (tick_amount - 1))
        [step, tick_amount, step * tick_amount]
      end
      private_class_method :count_scale_for

      def self.blank_count_axis?(type, series)
        return false if category_chart?(type, series) || horizontal_value_axis?(type)
        return false unless integer_ticks?(type, series: series)

        plotted_y_values(series).grep(Integer).none?(&:positive?)
      end
      private_class_method :blank_count_axis?

      def self.nice_count_step(raw)
        return 1 if raw <= 1

        magnitude = 10**Math.log10(raw).floor
        fraction = raw / magnitude
        candidate = NICE_COUNT_FRACTIONS.find { |value| value >= fraction && whole_step?(value, magnitude) } || 10
        (candidate * magnitude).round
      end
      private_class_method :nice_count_step

      def self.whole_step?(fraction, magnitude)
        step = fraction * magnitude
        (step - step.round).abs < 1e-6
      end
      private_class_method :whole_step?

      def self.sparse_line_series?(series)
        entries = Array(series)
        return false if entries.empty?

        entries.all? do |entry|
          points = entry.is_a?(Hash) ? Array(entry[:data] || entry["data"]) : Array(entry)
          points.size < 2
        end
      end
      private_class_method :sparse_line_series?

      def self.integer_y_values?(series)
        return false if series.nil?

        plotted_y_values(series).all?(Integer)
      end
      private_class_method :integer_y_values?

      def self.plotted_y_values(series)
        series_entries(series).flat_map { |entry| series_entry_y_values(entry) }
      end
      private_class_method :plotted_y_values

      def self.series_entries(series)
        case series
        when nil
          []
        when Hash
          [series]
        else
          Array(series)
        end
      end
      private_class_method :series_entries

      def self.series_entry_y_values(entry)
        points = if entry.is_a?(Hash)
                   entry[:data] || entry["data"] || entry[:y] || entry["y"]
                 else
                   entry
                 end

        Array(points).flat_map { |point| point_y_value(point) }
      end
      private_class_method :series_entry_y_values

      def self.point_y_value(point)
        case point
        when Hash
          [point[:y] || point["y"]]
        when Array
          [point.last]
        else
          [point]
        end
      end
      private_class_method :point_y_value

      def initialize(widget, link_policy: nil)
        @widget = widget
        @link_policy = link_policy
      end

      def compact?
        widget.view_variant == :compact
      end

      def href
        return unless widget.link_to.present?

        if link_policy
          link_policy.call(widget.link_to)
        else
          RecordingStudioAdmin::UrlSafety.safe_href(widget.link_to)
        end
      end

      def compact_href
        href if compact?
      end

      def link_label
        widget.link_label.presence || "Admin screen"
      end

      def compact_tooltip_text
        "Open #{link_label}" if compact_href.present?
      end

      def header_subtitle
        widget.subtitle.presence
      end

      def period_label
        metadata_value(:period_label) if widget.show_period
      end

      def compact_period_label
        return compact_list_period_label if widget.type == :list

        period_label unless widget.type == :progress
      end

      def compact_metric_value
        return unless widget.show_metric

        value = metric_value
        with_unit_prefix(value, compact_number(value) || value)
      end

      def compact_metric_tooltip_text
        value = metric_value
        return unless value.is_a?(Numeric)
        return unless compact_number(value)

        with_unit_prefix(value, exact_number(value))
      end

      def compact_unit_label
        unit_label if unit_label.present?
      end

      def compact_list_preview_mode
        preview_mode = widget.list_options&.[](:compact_preview).presence || :text_summary
        preview_mode.to_s.downcase.to_sym
      end

      def compact_list_visual_stack?
        compact_list_preview_mode == :visual_stack
      end

      def compact_list_text_summary(limit: 2)
        text_items = list_items.first(limit).map { |item| list_item_text(item) }.compact_blank
        return if text_items.empty?

        remainder = [list_count - text_items.size, 0].max
        summary = text_items.join(", ")
        remainder.positive? ? "#{summary} +#{remainder}" : summary
      end

      def compact_list_visual_items(limit: 3)
        list_items.first(limit)
      end

      def list_count
        list_items.count
      end

      def list_item_text(item)
        return item unless item.is_a?(Hash)

        item[:text] || item[:label]
      end

      def list_item_avatar_name(item)
        avatar = item[:avatar] if item.is_a?(Hash)
        return avatar[:name] || avatar["name"] if avatar.respond_to?(:[])
        return avatar if avatar.present?

        list_item_text(item)
      end

      def unit_label
        metadata_value(:unit_label)
      end

      def unit_prefix
        metadata_value(:unit_prefix)
      end

      def full_metric_value
        with_unit_prefix(widget.value, widget.value)
      end

      def progress_value
        metadata_value(:progress_value)
      end

      def progress_max
        metadata_value(:progress_max) || 100
      end

      def progress_label
        metadata_value(:progress_label)
      end

      def progress_variant
        metadata_value(:progress_variant) || :default
      end

      def mini_chart_type
        self.class.renderable_chart_type(widget.chart_type.presence || :area, default: :area)
      end

      def chart_type(default: :line)
        self.class.renderable_chart_type(widget.chart_type, default: default)
      end

      def integer_ticks?
        self.class.integer_ticks?(chart_type, series: widget.series, chart_options: widget.chart_options)
      end

      def compact_ticks?
        self.class.compact_ticks?(chart_type, series: widget.series, chart_options: widget.chart_options)
      end

      def mini_chart_integer_ticks?
        self.class.integer_ticks?(
          mini_chart_type,
          series: widget.series,
          default: :area,
          chart_options: widget.chart_options
        )
      end

      def mini_chart_options
        return geo_mini_chart_options if geo_chart_type?(mini_chart_type)
        return pie_or_donut_mini_chart_options if %i[pie donut].include?(mini_chart_type.to_s.downcase.to_sym)
        return gauge_mini_chart_options if gauge_chart_type?(mini_chart_type)

        default_mini_chart_options.deep_merge(widget.chart_options || {})
      end

      def full_list_items
        list_items.first(FULL_LIST_LIMIT)
      end

      def change_text_class
        case RecordingStudioAdmin::WidgetChangeSemantics.tone(
          change: widget.change,
          good_when: widget.change_good_when
        )
        when :success
          "text-[var(--color-success-background-color)]"
        when :danger
          "text-[var(--color-danger-background-color)]"
        else
          "text-[var(--surface-muted-content-color)]"
        end
      end

      private

      attr_reader :widget, :link_policy

      def metric_value
        return widget.value if widget.value.present?

        list_count if widget.type == :list
      end

      def list_items
        Array(widget.items)
      end

      def compact_list_period_label
        period_label
      end

      def metadata_value(key)
        widget.metadata&.[](key).presence || widget.metadata&.[](key.to_s).presence
      end

      def with_unit_prefix(value, formatted)
        prefix = unit_prefix
        return formatted if prefix.blank? || !value.is_a?(Numeric)

        text = formatted.to_s
        return "#{prefix}#{text}" unless text.start_with?("-")

        "-#{prefix}#{text.delete_prefix('-')}"
      end

      def compact_number(value)
        return unless value.is_a?(Numeric)

        absolute_value = value.abs
        suffixes = [
          [1_000_000_000_000, "T"],
          [1_000_000_000, "B"],
          [1_000_000, "M"],
          [1_000, "K"]
        ]
        threshold, suffix = suffixes.find { |candidate_threshold, _| absolute_value >= candidate_threshold }
        return unless threshold

        formatted = format("%.1f", value.to_f / threshold).sub(/\.0\z/, "")
        "#{formatted}#{suffix}"
      end

      def exact_number(value)
        number_string = defined?(BigDecimal) && value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s
        match = number_string.match(/\A(?<sign>-?)(?<integer>\d+)(?<fraction>\.\d+)?\z/)
        return number_string unless match

        integer = match[:integer].reverse.gsub(/(\d{3})(?=\d)/, "\\1,").reverse
        "#{match[:sign]}#{integer}#{match[:fraction]}"
      end

      def gauge_mini_chart_options
        default_mini_chart_options.deep_merge(
          plotOptions: {
            radialBar: {
              dataLabels: {
                name: { show: false },
                value: { show: false }
              }
            }
          }
        ).deep_merge(widget.chart_options || {})
      end

      def pie_or_donut_mini_chart_options
        self.class.hidden_grid
            .deep_merge(widget.chart_options || {})
            .deep_merge(
              chart: { sparkline: { enabled: true }, toolbar: { show: false } },
              legend: { show: false },
              tooltip: { enabled: false },
              dataLabels: { enabled: false }
            )
      end

      def geo_mini_chart_options
        options = widget.chart_options || {}
        return options unless compact?

        options.deep_merge(legend: "none")
      end

      def default_mini_chart_options
        {
          chart: { sparkline: { enabled: true }, toolbar: { show: false } },
          markers: { size: 0 },
          tooltip: { enabled: false },
          xaxis: {
            labels: { show: false },
            axisBorder: { show: false },
            axisTicks: { show: false }
          },
          yaxis: { show: false },
          legend: { show: false },
          dataLabels: { enabled: false }
        }.merge(self.class.hidden_grid)
      end

      def geo_chart_type?(value)
        value.to_s.downcase.to_sym == :geochart
      end

      def gauge_chart_type?(value)
        value.to_s.downcase.to_sym == :gauge
      end
    end
  end
end
