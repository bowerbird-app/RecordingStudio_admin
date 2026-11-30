# frozen_string_literal: true

require "test_helper"
require "ostruct"
require_relative "../app/helpers/recording_studio_admin/widget_rendering_helper"

class WidgetPresenterTest < Minitest::Test
  def test_uses_injected_link_policy_for_admin_specific_link_behavior
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(link_to: "/admin/screens/activity", view_variant: :compact),
      link_policy: ->(url) { "#{url}?anchor_url=%2Forigin" }
    )

    assert presenter.compact?
    assert_equal "/admin/screens/activity?anchor_url=%2Forigin", presenter.href
    assert_equal "/admin/screens/activity?anchor_url=%2Forigin", presenter.compact_href
    assert_equal "Open Activity", presenter.compact_tooltip_text
  end

  def test_falls_back_to_safe_href_without_admin_controller_helpers
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(link_to: "javascript:alert(1)")
    )

    assert_equal "#", presenter.href
  end

  def test_reads_display_metadata_from_symbol_or_string_keys
    symbol_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(metadata: { period_label: "This week", progress_value: 8 })
    )
    string_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(metadata: { "unit_label" => "requests", "progress_max" => 12 })
    )

    assert_equal "This week", symbol_presenter.period_label
    assert_equal 8, symbol_presenter.progress_value
    assert_equal "requests", string_presenter.unit_label
    assert_equal 12, string_presenter.progress_max
  end

  def test_compact_list_preview_uses_count_period_and_text_summary
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        type: :list,
        value: nil,
        subtitle: "Latest five users",
        list_options: { compact_preview: :text_summary },
        items: [
          { text: "one@example.com" },
          { label: "two@example.com" },
          { text: "three@example.com" }
        ]
      )
    )

    assert_equal 3, presenter.compact_metric_value
    assert_nil presenter.compact_unit_label
    assert_nil presenter.compact_period_label
    assert_equal :text_summary, presenter.compact_list_preview_mode
    assert_equal "one@example.com, two@example.com +1", presenter.compact_list_text_summary
  end

  def test_compact_list_preview_prefers_metadata_period_and_avatar_names
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        type: :list,
        value: nil,
        metadata: { period_label: "This week" },
        list_options: { compact_preview: :visual_stack },
        items: [
          { text: "Ada", avatar: { name: "Ada Lovelace" } },
          { text: "Grace" }
        ]
      )
    )

    assert_equal "This week", presenter.compact_period_label
    assert presenter.compact_list_visual_stack?
    assert_equal "Ada Lovelace", presenter.list_item_avatar_name(presenter.compact_list_visual_items.first)
    assert_equal "Grace", presenter.list_item_avatar_name(presenter.compact_list_visual_items.last)
  end

  def test_compact_metric_value_shortens_large_numbers_with_exact_tooltip
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: 23_635.64)
    )

    assert_equal "23.6K", presenter.compact_metric_value
    assert_equal "23,635.64", presenter.compact_metric_tooltip_text
  end

  def test_compact_metric_value_leaves_small_numbers_without_tooltip
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: 999)
    )

    assert_equal 999, presenter.compact_metric_value
    assert_nil presenter.compact_metric_tooltip_text
  end

  def test_compact_metric_value_leaves_nonnumeric_values_without_tooltip
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: "pending")
    )

    assert_equal "pending", presenter.compact_metric_value
    assert_nil presenter.compact_metric_tooltip_text
  end

  def test_unit_prefix_compacts_a_numeric_metric_and_the_exact_tooltip
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: 3432.5, metadata: { unit_prefix: "$" })
    )

    assert_equal "$", presenter.unit_prefix
    assert_equal "$3.4K", presenter.compact_metric_value
    assert_equal "$3,432.5", presenter.compact_metric_tooltip_text
    assert_equal "$3432.5", presenter.full_metric_value
  end

  def test_unit_prefix_reads_a_string_key_and_prefixes_a_small_number
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: 12, metadata: { "unit_prefix" => "$" })
    )

    assert_equal "$", presenter.unit_prefix
    assert_equal "$12", presenter.compact_metric_value
    assert_nil presenter.compact_metric_tooltip_text
    assert_equal "$12", presenter.full_metric_value
  end

  def test_unit_prefix_keeps_a_negative_sign_in_front
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: -3432.5, metadata: { unit_prefix: "$" })
    )

    assert_equal "-$3.4K", presenter.compact_metric_value
    assert_equal "-$3,432.5", presenter.compact_metric_tooltip_text
    assert_equal "-$3432.5", presenter.full_metric_value
  end

  def test_unit_prefix_and_unit_label_both_apply
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: 3432.5, metadata: { unit_prefix: "$", unit_label: "/day" })
    )

    assert_equal "$3.4K", presenter.compact_metric_value
    assert_equal "$3,432.5", presenter.compact_metric_tooltip_text
    assert_equal "$3432.5", presenter.full_metric_value
    assert_equal "/day", presenter.unit_label
    assert_equal "/day", presenter.compact_unit_label
  end

  def test_unit_prefix_ignores_a_string_value
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: "pending", metadata: { unit_prefix: "$", unit_label: "/day" })
    )

    assert_equal "pending", presenter.compact_metric_value
    assert_nil presenter.compact_metric_tooltip_text
    assert_equal "pending", presenter.full_metric_value
    assert_equal "/day", presenter.unit_label
  end

  def test_metric_without_a_prefix_matches_the_previous_display
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(value: 23_635.64, metadata: { unit_label: "requests" })
    )

    assert_nil presenter.unit_prefix
    assert_equal "23.6K", presenter.compact_metric_value
    assert_equal "23,635.64", presenter.compact_metric_tooltip_text
    assert_equal 23_635.64, presenter.full_metric_value
    assert_equal "requests", presenter.unit_label
  end

  def test_sparse_line_draws_a_marker_and_a_longer_line_does_not
    one_point = [{ name: "Activities", data: [{ x: "Oct 27", y: 1 }] }]
    two_points = [{ name: "Activities", data: [{ x: "Oct 26", y: 2 }, { x: "Oct 27", y: 1 }] }]

    marker_options = RecordingStudioAdmin::Widgets::Presenter.method(:marker_options_for_sparse_line)

    assert_equal({ markers: { size: 5 } }, marker_options.call(:line, one_point))
    assert_equal({ markers: { size: 5 } }, marker_options.call(:area, one_point))
    assert_equal({}, marker_options.call(:line, two_points))
    assert_equal({}, marker_options.call(:column, one_point))
  end

  def test_full_list_keeps_the_first_five_items
    items = 7.times.map { |index| { text: "user#{index}@example.com" } }
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(type: :list, items: items, view_variant: nil)
    )

    assert_equal 5, presenter.full_list_items.size
    assert_equal "user0@example.com", presenter.full_list_items.first[:text]
    assert_equal "user4@example.com", presenter.full_list_items.last[:text]
    assert_equal "h-[26rem]", RecordingStudioAdmin::Widgets::Presenter::FULL_CARD_HEIGHT_CLASS
    assert_equal 200, RecordingStudioAdmin::Widgets::Presenter::FULL_CHART_HEIGHT
  end

  def test_compact_gauge_hides_the_center_value_without_dropping_host_formatters
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        chart_type: :gauge,
        chart_options: {
          labels: ["Success rate"],
          dataLabels: { formatter: "function (value) { return Math.round(value) + '%'; }" }
        }
      )
    )
    options = presenter.mini_chart_options

    assert_equal false, options.dig(:plotOptions, :radialBar, :dataLabels, :name, :show)
    assert_equal false, options.dig(:plotOptions, :radialBar, :dataLabels, :value, :show)
    assert_equal "function (value) { return Math.round(value) + '%'; }", options.dig(:dataLabels, :formatter)
    assert_equal ["Success rate"], options[:labels]
  end

  def test_builds_mini_chart_options_without_overwriting_custom_options
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_options: { chart: { height: 96 }, colors: ["#123456"] })
    )
    options = presenter.mini_chart_options

    assert_equal true, options.dig(:chart, :sparkline, :enabled)
    assert_equal false, options.dig(:chart, :toolbar, :show)
    assert_equal 96, options.dig(:chart, :height)
    assert_equal ["#123456"], options[:colors]
  end

  def test_compact_geo_mini_chart_options_hide_legend_scale
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        chart_type: :geo,
        chart_options: { geo: { map: "world", key_field: "iso2" }, chart: { height: 260 } }
      )
    )
    options = presenter.mini_chart_options

    assert_equal({ map: "world", key_field: "iso2" }, options[:geo])
    assert_equal "none", options[:legend]
    assert_nil options.dig(:chart, :sparkline, :enabled)
    assert_equal 260, options.dig(:chart, :height)
  end

  def test_full_size_geo_mini_chart_options_keep_legend_config
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        chart_type: :geo,
        chart_options: { geo: { map: "world", key_field: "iso2" }, legend: { textStyle: { color: "#000" } } },
        view_variant: nil
      )
    )
    options = presenter.mini_chart_options

    assert_equal({ map: "world", key_field: "iso2" }, options[:geo])
    assert_equal({ textStyle: { color: "#000" } }, options[:legend])
    assert_nil options.dig(:chart, :sparkline, :enabled)
  end

  def test_plot_series_gives_a_repeated_hour_label_its_own_category
    series = [
      { name: "Requests", data: [{ x: "Nov 10 9am", y: 1 }, { x: "3pm", y: 1 }, { x: "3pm", y: 2 }] },
      { name: "Errors", data: [{ x: "Nov 10 9am", y: 0 }, { x: "3pm", y: 1 }, { x: "3pm", y: 1 }] }
    ]

    plotted = RecordingStudioAdmin::Widgets::Presenter.plot_series(series)
    labels = plotted.map { |entry| entry[:data].map { |point| point[:x] } }

    assert_equal [["Nov 10 9am", "3pm", "3pm\u200b"]], labels.uniq
    counts = plotted[0][:data].map { |point| point[:y] }
    assert_equal [1, 1, 2], counts
    assert_equal "3pm", series[0][:data][2][:x]
    assert_equal [{ name: "Counts", data: [1, 2, 3] }],
                 RecordingStudioAdmin::Widgets::Presenter.plot_series([{ name: "Counts", data: [1, 2, 3] }])
  end

  def test_readable_axis_options_thin_category_labels_and_leave_room_above_a_flat_peak
    series = [{ name: "Requests", data: [{ x: "Nov 7", y: 24 }, { x: "Nov 8", y: 24 }] }]

    options = RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:line, series)

    assert_equal "category", options.dig(:xaxis, :type)
    assert_equal 6, options.dig(:xaxis, :tickAmount)
    assert_equal true, options.dig(:xaxis, :labels, :hideOverlappingLabels)
    assert_equal 0, options.dig(:xaxis, :labels, :rotate)
    assert_nil options.dig(:xaxis, :overwriteCategories)
    assert_equal 6, options.dig(:yaxis, :tickAmount)
    assert_equal 0, options.dig(:yaxis, :min)
    assert_operator options.dig(:yaxis, :max), :>, 24
    assert_equal 5, options.dig(:yaxis, :stepSize)
    assert_equal 30, options.dig(:yaxis, :max)
  end

  def test_count_axis_picks_the_tight_nice_scale
    {
      0 => [1, 4, 4],
      7 => [2, 5, 10],
      40 => [10, 5, 50],
      2_409 => [500, 6, 3_000],
      1_200_000 => [250_000, 6, 1_500_000]
    }.each do |peak, (step, tick_amount, axis_max)|
      series = [{ name: "Counts", data: peak.zero? ? [] : [{ x: "Mon", y: peak }] }]
      axis = RecordingStudioAdmin::Widgets::Presenter.chart_render_options(:line, series).fetch(:yaxis)
      ticks = (0..tick_amount).map { |index| index * step }

      assert_equal 0, axis.fetch(:min), peak
      assert_equal step, axis.fetch(:stepSize), peak
      assert_equal tick_amount, axis.fetch(:tickAmount), peak
      assert_equal axis_max, axis.fetch(:max), peak
      assert_equal step * tick_amount, axis.fetch(:max), peak
      assert_includes 4..6, tick_amount, peak
      assert_equal ticks.uniq, ticks, peak
      assert ticks.all?(Integer), peak
      assert_operator axis.fetch(:max), :>=, peak, peak
    end

    zero = [{ name: "Counts", data: [{ x: "Mon", y: 0 }] }]
    zero_axis = RecordingStudioAdmin::Widgets::Presenter.chart_render_options(:line, zero).fetch(:yaxis)
    assert_equal 4, zero_axis.fetch(:max)
    assert_equal 1, zero_axis.fetch(:stepSize)
  end

  def test_multi_day_hour_axis_shows_round_hours_and_repeats_the_day
    labels = hour_axis_fixture(from: Time.utc(2026, 11, 7), count: 120)
    series = [{ name: "Requests", data: labels.map { |label| { x: label, y: 1 } } }]

    options = RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:line, series)
    visible = options.dig(:xaxis, :overwriteCategories).reject(&:empty?)

    assert_equal [
      "Nov 7 12am", "12pm",
      "Nov 8 12am", "12pm",
      "Nov 9 12am", "12pm",
      "Nov 10 12am", "12pm",
      "Nov 11 12am", "12pm"
    ], visible
    assert_nil options.dig(:xaxis, :tickAmount)
    assert_equal false, options.dig(:xaxis, :labels, :hideOverlappingLabels)
    assert_equal 0, options.dig(:xaxis, :labels, :rotate)
  end

  def test_hour_axis_adds_the_day_when_the_first_visible_tick_is_not_midnight
    times = (7..9).flat_map do |day|
      (1..23).map { |hour| Time.utc(2026, 11, day, hour) }
    end
    labels = hour_axis_labels_for(times)
    series = [{ name: "Requests", data: labels.map { |label| { x: label, y: 1 } } }]

    options = RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:line, series)
    visible = options.dig(:xaxis, :overwriteCategories).reject(&:empty?)

    assert_equal [
      "Nov 7 6am", "12pm", "6pm",
      "Nov 8 6am", "12pm", "6pm",
      "Nov 9 6am", "12pm", "6pm"
    ], visible
  end

  def test_horizontal_bar_value_axis_uses_unique_integer_ticks
    series = [{ name: "Items", data: [{ x: "Oct 1", y: 4 }, { x: "Oct 8", y: 1 }, { x: "Oct 9", y: 2 }] }]

    options = RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:bar, series)
    axis = options.fetch(:xaxis)
    ticks = (0..axis.fetch(:tickAmount)).map { |index| axis.fetch(:min) + (index * axis.fetch(:stepSize)) }

    assert_equal ticks.uniq, ticks
    assert ticks.all?(Integer)
    assert_includes ticks, 1
    assert_includes ticks, 4
    assert_equal 0, axis.fetch(:min)
    assert_equal 5, axis.fetch(:max)
    assert_equal 5, axis.fetch(:tickAmount)
    assert_equal 1, axis.fetch(:stepSize)
    assert_equal false, axis.fetch(:forceNiceScale)
    assert_equal 0, axis.fetch(:decimalsInFloat)
    assert_nil options.dig(:xaxis, :type)
    assert_equal "category", options.dig(:yaxis, :type)
    assert_nil options.dig(:yaxis, :max)
    assert_equal false, options.dig(:chart, :animations, :enabled)
    assert_equal false, options.dig(:grid, :show)
    assert_equal axis.fetch(:stepSize), options.dig(:yaxis, :stepSize)

    column = RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:column, series)
    column_axis = column.fetch(:yaxis)
    column_ticks = (0..column_axis.fetch(:tickAmount)).map do |index|
      column_axis.fetch(:min) + (index * column_axis.fetch(:stepSize))
    end

    assert_equal ticks, column_ticks
    assert_equal "category", column.dig(:xaxis, :type)
    assert_nil column[:grid]
  end

  def test_plot_series_groups_horizontal_bar_days_into_weeks_past_the_row_cap
    with_bar_buckets do
      monday = Date.new(2026, 6, 1)
      series = date_bar_series((0..14).map { |offset| monday + offset })
      original = series.first[:data].map(&:dup)

      plotted = RecordingStudioAdmin::Widgets::Presenter.plot_series(series, type: :bar)
      points = plotted.first.fetch(:data)
      options = RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:bar, plotted)
      axis = options.fetch(:xaxis)
      ticks = (0..axis.fetch(:tickAmount)).map { |index| axis.fetch(:min) + (index * axis.fetch(:stepSize)) }

      assert_equal(["Jun 1", "Jun 8", "Jun 15"], points.map { |point| point[:x] })
      assert_equal([7, 7, 1], points.map { |point| point[:y] })
      assert_operator points.size, :<=, RecordingStudioAdmin::HorizontalBarBuckets::MAX_ROWS
      assert_equal original, series.first[:data]
      assert_equal 0, axis.fetch(:min)
      assert_equal 10, axis.fetch(:max)
      assert_equal 2, axis.fetch(:stepSize)
      assert_equal 2, options.dig(:yaxis, :stepSize)
      assert ticks.all?(Integer)
      assert_equal false, axis.fetch(:forceNiceScale)
      assert_equal 0, axis.fetch(:decimalsInFloat)
      assert_equal false, options.dig(:chart, :animations, :enabled)
      assert_equal false, options.dig(:grid, :show)
      assert_nil options.dig(:yaxis, :tickAmount)
      assert_equal false, options.dig(:yaxis, :labels, :hideOverlappingLabels)

      stacked = RecordingStudioAdmin::Widgets::Presenter.plot_series(series, type: :stacked_bar)
      assert_equal(points.map { |point| point[:x] }, stacked.first.fetch(:data).map { |point| point[:x] })
    end
  end

  def test_plot_series_groups_horizontal_bar_days_into_months_then_years
    with_bar_buckets do
      days = (0..99).map { |offset| Date.new(2026, 1, 1) + offset }
      months = RecordingStudioAdmin::Widgets::Presenter.plot_series(date_bar_series(days), type: :bar)
      month_points = months.first.fetch(:data)

      assert_equal(["Jan 2026", "Feb", "Mar", "Apr"], month_points.map { |point| point[:x] })
      assert_equal([31, 28, 31, 10], month_points.map { |point| point[:y] })

      month_labels = RecordingStudioAdmin::DateAxisLabels.call(
        (0..12).map { |offset| Time.utc(2026, 1, 1) + offset.months },
        bucket: :month
      )
      yearly = RecordingStudioAdmin::Widgets::Presenter.plot_series(labeled_bar_series(month_labels), type: :bar)
      year_points = yearly.first.fetch(:data)

      assert_equal(%w[2026 2027], year_points.map { |point| point[:x] })
      assert_equal([12, 1], year_points.map { |point| point[:y] })
    end
  end

  def test_plot_series_keeps_short_non_date_and_vertical_series
    with_bar_buckets do
      short = date_bar_series((0..11).map { |offset| Date.new(2026, 6, 1) + offset })
      names = [{ name: "Items", data: (1..13).map { |index| { x: "Folder #{index}", y: 1 } } }]
      long = date_bar_series((0..14).map { |offset| Date.new(2026, 6, 1) + offset })

      assert_equal 12, RecordingStudioAdmin::Widgets::Presenter.plot_series(short, type: :bar).first.fetch(:data).size
      assert_equal 13, RecordingStudioAdmin::Widgets::Presenter.plot_series(names, type: :bar).first.fetch(:data).size
      assert_equal 15,
                   RecordingStudioAdmin::Widgets::Presenter.plot_series(long, type: :column).first.fetch(:data).size
      assert_equal 15, RecordingStudioAdmin::Widgets::Presenter.plot_series(long).first.fetch(:data).size
    end
  end

  def test_chart_render_options_hide_the_grid_for_each_apex_chart_type
    series = [{ name: "Counts", data: [{ x: "Mon", y: 2 }, { x: "Tue", y: 4 }] }]
    types = RecordingStudioAdmin::Widgets::Presenter::SUPPORTED_CHART_TYPES - [:geochart]

    types.each do |type|
      options = RecordingStudioAdmin::Widgets::Presenter.chart_render_options(type, series)

      assert_equal false, options.dig(:grid, :show), "#{type} screen and widget charts"
    end

    numeric = RecordingStudioAdmin::Widgets::Presenter.chart_render_options(
      :line,
      [{ name: "Counts", data: [1, 2, 3] }]
    )
    assert_equal false, numeric.dig(:grid, :show)
  end

  def test_chart_render_options_let_host_chart_options_show_the_grid
    series = [{ name: "Counts", data: [{ x: "Mon", y: 2 }, { x: "Tue", y: 4 }] }]
    host = { grid: { show: true } }
    types = RecordingStudioAdmin::Widgets::Presenter::SUPPORTED_CHART_TYPES - [:geochart]

    types.each do |type|
      options = RecordingStudioAdmin::Widgets::Presenter.chart_render_options(type, series, chart_options: host)

      assert_equal true, options.dig(:grid, :show), type.inspect
    end

    bar = RecordingStudioAdmin::Widgets::Presenter.chart_render_options(
      :bar,
      series,
      chart_options: { grid: { show: true }, colors: ["#123456"] }
    )

    assert_equal true, bar.dig(:grid, :show)
    assert_equal ["#123456"], bar[:colors]
    assert_equal false, bar.dig(:chart, :animations, :enabled)
    assert_equal "category", bar.dig(:yaxis, :type)
  end

  def test_mini_chart_options_hide_the_grid_unless_the_host_shows_it
    series = [{ name: "Counts", data: [{ x: "Mon", y: 2 }] }]
    types = RecordingStudioAdmin::Widgets::Presenter::SUPPORTED_CHART_TYPES - [:geochart]

    types.each do |type|
      presenter = RecordingStudioAdmin::Widgets::Presenter.new(
        resolved_widget(chart_type: type, series: series, chart_options: {})
      )

      assert_equal false, presenter.mini_chart_options.dig(:grid, :show), type.inspect
    end

    shown = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :area, series: series, chart_options: { grid: { show: true } })
    )
    assert_equal true, shown.mini_chart_options.dig(:grid, :show)

    pie = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        chart_type: :donut,
        series: [1, 2],
        chart_options: { grid: { show: true }, colors: ["#abcdef"] }
      )
    )
    pie_options = pie.mini_chart_options

    assert_equal true, pie_options.dig(:grid, :show)
    assert_equal ["#abcdef"], pie_options[:colors]
    assert_equal true, pie_options.dig(:chart, :sparkline, :enabled)
    assert_equal false, pie_options.dig(:legend, :show)
  end

  def test_readable_axis_options_skip_compact_charts_and_numeric_series
    category = [{ name: "Requests", data: [{ x: "3pm", y: 1 }] }]
    numeric = [{ name: "Counts", data: [1, 2, 3] }]

    assert_empty RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:line, category, compact: true)
    assert_empty RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:line, numeric)
    assert_empty RecordingStudioAdmin::Widgets::Presenter.readable_axis_options(:pie, category)
  end

  def test_integer_ticks_for_integer_series_and_not_geo_or_gauge
    integer_series = [{ name: "Counts", data: [1, 2, 3] }]
    xy_series = [{ name: "Counts", data: [{ x: "Mon", y: 4 }, { x: "Tue", y: 5 }] }]
    fractional_series = [{ name: "Rates", data: [1.5, 2.25] }]
    whole_float_series = [{ name: "Rates", data: [3.0, 4.0] }]

    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:area, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:line, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:column, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:bar, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:radar, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:area, series: xy_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:area, series: fractional_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:area, series: whole_float_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:area)
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:area, series: [{ name: "Counts", data: [] }])
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:geochart, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:geo, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:gauge, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:pie, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:donut, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(
      :area,
      series: integer_series,
      chart_options: { integer_ticks: false }
    )

    count_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :area, series: integer_series)
    )
    assert count_presenter.integer_ticks?
    assert count_presenter.mini_chart_integer_ticks?

    fractional_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :area, series: fractional_series)
    )
    refute fractional_presenter.integer_ticks?
    refute fractional_presenter.mini_chart_integer_ticks?

    opted_out_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :area, series: integer_series, chart_options: { integer_ticks: false })
    )
    refute opted_out_presenter.integer_ticks?
    refute opted_out_presenter.mini_chart_integer_ticks?

    geo_presenter = RecordingStudioAdmin::Widgets::Presenter.new(resolved_widget(chart_type: :geo))
    refute geo_presenter.integer_ticks?
    refute geo_presenter.mini_chart_integer_ticks?
  end

  def test_compact_ticks_follow_count_charts
    integer_series = [{ name: "Counts", data: [1200, 2400] }]
    fractional_series = [{ name: "Rates", data: [1.5, 2.25] }]

    assert RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:line, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:column, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:bar, series: integer_series)
    assert RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:area, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:line, series: fractional_series)
    refute RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:line, series: nil)
    refute RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:geochart, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:gauge, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(:pie, series: integer_series)
    refute RecordingStudioAdmin::Widgets::Presenter.compact_ticks?(
      :column,
      series: integer_series,
      chart_options: { integer_ticks: false }
    )

    count_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :line, series: integer_series)
    )
    assert count_presenter.compact_ticks?

    fractional_presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :line, series: fractional_series)
    )
    refute fractional_presenter.compact_ticks?
  end

  def test_maps_legacy_geo_chart_type_to_flat_pack_geochart
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(chart_type: :geo)
    )

    assert_equal :geochart, RecordingStudioAdmin::Widgets::Presenter.renderable_chart_type(:geo)
    assert_equal :geochart, presenter.chart_type
    assert_equal :geochart, presenter.mini_chart_type
  end

  def test_helper_renders_full_widget_body_and_chart_with_custom_safe_link_policy
    view = FakeWidgetView.new
    widget = resolved_widget(link_to: "/reports", view_variant: nil)

    assert_equal "rendered recording_studio_admin/shared/widget", view.render_recording_studio_widget(widget)
    assert_equal "recording_studio_admin/shared/widget", view.rendered_partial
    assert_equal "/reports", view.rendered_locals.fetch(:presenter).href

    assert_equal "rendered recording_studio_admin/shared/widgets/chart",
                 view.render_recording_studio_chart_widget(widget)
    assert_equal "recording_studio_admin/shared/widgets/chart", view.rendered_partial

    assert_equal "rendered recording_studio_admin/shared/widgets/chart",
                 view.render_recording_studio_widget_body(widget)
    assert_equal "recording_studio_admin/shared/widgets/chart", view.rendered_partial
  end

  def test_helper_builds_async_widget_frame_src_from_current_query
    view = FakeWidgetView.new
    widget = resolved_widget(key: "widgets.users.total")

    assert_equal "/admin/sections/users/widgets/widgets.users.total?anchor_url=%2Froot&widget_view_variant=compact",
                 view.recording_studio_widget_frame_src(parent: :section, parent_key: "users", widget: widget)
    assert_equal ["users", "widgets.users.total", { "anchor_url" => "/root", widget_view_variant: :compact }],
                 view.section_widget_path_args
  end

  def test_helper_builds_a_card_screen_frame_src
    view = FakeWidgetView.new
    widget = resolved_widget(key: "widgets.users.total", view_variant: :card)

    src = view.recording_studio_widget_frame_src(parent: :screen, parent_key: "users", widget: widget)

    assert_includes src, "widget_view_variant=card"
    assert_includes src, "widget_render_variant=card"
    assert_equal :card, view.screen_widget_path_args.last[:widget_render_variant]
  end

  def test_helper_screen_frame_src_falls_back_to_compact_for_an_unknown_variant
    view = FakeWidgetView.new
    widget = resolved_widget(key: "widgets.users.total", view_variant: :tiny)

    src = view.recording_studio_widget_frame_src(
      parent: :screen,
      parent_key: "users",
      widget: widget,
      usage_variant: "__default__"
    )

    assert_includes src, "widget_view_variant=__default__"
    assert_includes src, "widget_render_variant=compact"
    assert_equal :compact, view.screen_widget_path_args.last[:widget_render_variant]
  end

  def test_screen_async_frame_uses_a_declared_card_and_defaults_the_rest_to_compact
    view = FakeWidgetView.new
    card = resolved_widget(view_variant: :card)
    plain = resolved_widget(view_variant: nil)

    view.render_recording_studio_async_widget_frame(card, parent: :screen, parent_key: "users")

    assert_equal :card, view.rendered_locals.fetch(:widget).view_variant
    assert_equal :card, view.rendered_locals.fetch(:usage_variant)

    view.render_recording_studio_async_widget_frame(plain, parent: :screen, parent_key: "users")

    assert_equal :compact, view.rendered_locals.fetch(:widget).view_variant
    assert_equal "__default__", view.rendered_locals.fetch(:usage_variant)

    view.render_recording_studio_async_widget_frame(card, parent: :screen, parent_key: "users", variant: :tiny)

    assert_equal :compact, view.rendered_locals.fetch(:widget).view_variant
    assert_equal :card, view.rendered_locals.fetch(:usage_variant)
  end

  def test_section_async_frame_keeps_an_undeclared_variant
    view = FakeWidgetView.new
    widget = resolved_widget(view_variant: nil)

    view.render_recording_studio_async_widget_frame(widget, parent: :section, parent_key: "users")

    assert_nil view.rendered_locals.fetch(:widget).view_variant
    assert_equal "__default__", view.rendered_locals.fetch(:usage_variant)
  end

  def test_helper_builds_screen_async_frame_src_with_separate_usage_and_render_variants
    view = FakeWidgetView.new
    widget = resolved_widget(
      key: "widgets.users.total",
      metadata: { recording_studio_admin_widget_usage_index: 0 }
    )
    expected_src = "/admin/screens/users/widgets/widgets.users.total?" \
                   "anchor_url=%2Froot&widget_render_variant=compact&" \
                   "widget_usage_index=0&widget_view_variant=__default__"

    assert_equal expected_src, view.recording_studio_widget_frame_src(
      parent: :screen,
      parent_key: "users",
      widget: widget,
      usage_variant: "__default__"
    )
    assert_equal [
      "users",
      "widgets.users.total",
      {
        "anchor_url" => "/root",
        widget_view_variant: "__default__",
        widget_usage_index: 0,
        widget_render_variant: :compact
      }
    ], view.screen_widget_path_args
  end

  def test_plot_series_accepts_a_hash_string_keys_and_a_bare_value
    plotted = RecordingStudioAdmin::Widgets::Presenter.plot_series(
      { "name" => "Counts", "data" => [{ "x" => "Mon", "y" => 1 }, { "x" => "Mon", "y" => 2 }] }
    )

    assert_equal "Mon", plotted["data"][0]["x"]
    assert_equal "Mon\u200b", plotted["data"][1]["x"]
    assert_equal 7, RecordingStudioAdmin::Widgets::Presenter.plot_series(7)
  end

  def test_integer_ticks_count_array_points_and_skip_a_missing_series
    assert RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(
      :column,
      series: [{ data: [["Mon", 2], ["Tue", 3]] }]
    )
    refute RecordingStudioAdmin::Widgets::Presenter.integer_ticks?(:line, series: nil)
  end

  def test_change_text_class_marks_a_bad_move_as_danger
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(change: "-12%", change_good_when: :up, view_variant: nil)
    )

    assert_includes presenter.change_text_class, "danger"
    assert_equal "Recent activity", presenter.header_subtitle
  end

  def test_compact_progress_hides_the_period_and_shows_the_unit
    presenter = RecordingStudioAdmin::Widgets::Presenter.new(
      resolved_widget(
        type: :progress,
        metadata: { period_label: "This week", unit_label: "reviews" }
      )
    )

    assert_nil presenter.compact_period_label
    assert_equal "reviews", presenter.compact_unit_label
  end

  def test_helper_uses_usage_index_for_distinct_frame_ids
    view = FakeWidgetView.new
    first = resolved_widget(metadata: { recording_studio_admin_widget_usage_index: 0 })
    second = resolved_widget(metadata: { recording_studio_admin_widget_usage_index: 1 })

    refute_equal(
      view.recording_studio_widget_frame_id(parent: :screen, parent_key: "users", widget: first),
      view.recording_studio_widget_frame_id(parent: :screen, parent_key: "users", widget: second)
    )
  end

  private

  def resolved_widget(**overrides)
    defaults = {
      key: "widgets.activity.total",
      type: :chart,
      title: "Activity",
      subtitle: "Recent activity",
      description: nil,
      info: nil,
      value: 42,
      change: "+10%",
      change_good_when: :up,
      link_to: "/admin/screens/activity",
      link_label: "Activity",
      series: [{ name: "Activity", data: [1, 2, 3] }],
      chart_type: :area,
      chart_options: {},
      list_options: {},
      items: nil,
      rows: nil,
      metadata: {},
      view_variant: :compact,
      show_metric: true,
      show_change: true,
      show_period: true
    }

    RecordingStudioAdmin::Results::ResolvedWidget.new(**defaults, **overrides)
  end

  def with_bar_buckets(&block)
    with_date_axis_locale do
      Time.use_zone("UTC") do
        Time.stub(:now, Time.utc(2026, 11, 12, 12), &block)
      end
    end
  end

  def date_bar_series(dates)
    times = dates.map { |date| Time.zone.local(date.year, date.month, date.day) }
    labels = RecordingStudioAdmin::DateAxisLabels.call(times, bucket: :day)
    labeled_bar_series(labels)
  end

  def labeled_bar_series(labels)
    [{ name: "Items", data: labels.map { |label| { x: label, y: 1 } } }]
  end

  def hour_axis_fixture(from:, count:)
    hour_axis_labels_for(Array.new(count) { |offset| from + (offset * 3600) })
  end

  def hour_axis_labels_for(times)
    with_date_axis_locale do
      Time.use_zone("UTC") { RecordingStudioAdmin::DateAxisLabels.call(times, bucket: :hour) }
    end
  end

  def with_date_axis_locale
    locale_path = File.expand_path("../config/locales/en.yml", __dir__)
    load_path = I18n.load_path.dup
    expanded = File.expand_path(locale_path)
    already_loaded = I18n.load_path.any? { |path| File.expand_path(path) == expanded }
    I18n.load_path << locale_path unless already_loaded
    I18n.reload!
    yield
  ensure
    I18n.load_path = load_path
    I18n.reload!
  end

  class FakeWidgetView
    include RecordingStudioAdmin::WidgetRenderingHelper

    attr_reader :rendered_partial, :rendered_locals, :section_widget_path_args, :screen_widget_path_args

    def render(partial:, locals:)
      @rendered_partial = partial
      @rendered_locals = locals
      "rendered #{partial}"
    end

    def request
      Struct.new(:query_parameters).new({ "anchor_url" => "/root", "controller" => "ignored", "action" => "show" })
    end

    def section_widget_path(parent_key, widget_key, query)
      @section_widget_path_args = [parent_key, widget_key, query]
      "/admin/sections/#{parent_key}/widgets/#{widget_key}?#{query.to_query}"
    end

    def screen_widget_path(parent_key, widget_key, query)
      @screen_widget_path_args = [parent_key, widget_key, query]
      "/admin/screens/#{parent_key}/widgets/#{widget_key}?#{query.to_query}"
    end
  end
end
