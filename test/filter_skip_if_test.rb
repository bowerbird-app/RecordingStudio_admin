# frozen_string_literal: true

require "test_helper"

class FilterSkipIfTest < Minitest::Test
  Attempt = Struct.new(:completed_at, :flag, :name)

  class ArrayRelation
    attr_reader :rows

    def initialize(rows)
      @rows = rows
    end

    def count = rows.count
    def to_a = rows
    def limit(value) = self.class.new(rows.first(value))
    def offset(value) = self.class.new(rows.drop(value))

    def where(conditions)
      conditions.reduce(self) do |relation, (field, expected)|
        self.class.new(relation.rows.select { |row| matches_condition?(row.public_send(field), expected) })
      end
    end

    private

    def matches_condition?(actual, expected)
      return expected.cover?(actual) if expected.is_a?(Range)

      actual == expected
    end
  end

  AttemptsTotalWidget = RecordingStudioAdmin::Widget.new("widgets.action_attempts_skip.total") do
    title "Attempts"
    value { |context| context.query_result.count }
  end

  class ActionAttemptsScreen < RecordingStudioAdmin::Screen
    key "action_attempts_skip"
    title "Action attempts"
    query do |_context|
      today = Date.current
      noon = Time.zone.local(today.year, today.month, today.day, 12)
      ArrayRelation.new([
                          Attempt.new(noon - 7.days, "1", "recent"),
                          Attempt.new(noon - 60.days, "1", "old"),
                          Attempt.new(noon - 38.days, "1", "previous"),
                          Attempt.new(noon - 7.days, "0", "other")
                        ])
    end
    filter :date_range,
           field: :completed_at,
           default: :last_4_weeks,
           skip_if: ->(context) { context.filter_value(:stuck).to_s == "1" }
    filter :stuck, options: %w[1], field: :flag

    summary do
      label "Attempts"
    end

    chart do
      title "Attempts"
      series { |context| context.query_result.count }
    end

    table do
      column :name, sortable: false
    end

    widget "widgets.action_attempts_skip.total"
  end

  def setup
    @original_registry = RecordingStudioAdmin.instance_variable_get(:@registry)
    @original_admin_sections_resolver = RecordingStudioAdmin.configuration.admin_sections_resolver
    @original_zone = Time.zone
    RecordingStudioAdmin.instance_variable_set(:@registry, RecordingStudioAdmin::Registry.new)
    RecordingStudioAdmin.configuration.admin_sections_resolver = nil
    RecordingStudioAdmin.register_widget(AttemptsTotalWidget)
    RecordingStudioAdmin.register_screen(ActionAttemptsScreen)
    Time.zone = "UTC"
  end

  def teardown
    RecordingStudioAdmin.instance_variable_set(:@registry, @original_registry)
    RecordingStudioAdmin.configuration.admin_sections_resolver = @original_admin_sections_resolver
    Time.zone = @original_zone
  end

  def test_stuck_filter_skips_the_date_range_everywhere_counts_are_taken
    today = Date.new(2026, 9, 8)

    with_singleton_stub(Date, :current, today) do
      result = resolve(stuck: "1")
      frame = resolve_frame(stuck: "1")

      assert_equal %w[recent old previous], result.table.rows.map(&:name)
      assert_equal 3, result.table.result.total_count
      assert_equal 3, result.query_result.count
      assert_equal 3, result.summary.value
      assert_equal 3, result.query_result.previous_count
      assert_equal "0%", result.summary.change
      assert_equal 3, result.chart.series
      assert_equal 3, result.widgets.first.value
      assert_equal 3, frame.value
      assert_date_range_still_rendered(result, today)
    end
  end

  def test_date_range_still_applies_when_the_other_filter_is_off
    today = Date.new(2026, 9, 8)

    with_singleton_stub(Date, :current, today) do
      result = resolve({})
      frame = resolve_frame({})

      assert_equal %w[recent other], result.table.rows.map(&:name)
      assert_equal 2, result.table.result.total_count
      assert_equal 2, result.query_result.count
      assert_equal 2, result.summary.value
      assert_equal 1, result.query_result.previous_count
      assert_equal "+100%", result.summary.change
      assert_equal 2, result.chart.series
      assert_equal 2, result.widgets.first.value
      assert_equal 2, frame.value
      assert_date_range_still_rendered(result, today)
    end
  end

  private

  def resolve(params)
    with_access_allowed do
      RecordingStudioAdmin.resolve_screen(key: "action_attempts_skip", context: context_for(params))
    end
  end

  def resolve_frame(params)
    with_access_allowed do
      RecordingStudioAdmin::Resolvers::ScreenResolver.resolve_widget(
        key: "action_attempts_skip",
        widget_key: "widgets.action_attempts_skip.total",
        context: context_for(params)
      )
    end
  end

  def assert_date_range_still_rendered(result, today)
    date_filter = result.filters.find { |filter| filter.key == :date_range }

    assert_equal :date_range, date_filter.type
    assert_equal today - 27, date_filter.value.start_date
    assert_equal today, date_filter.value.end_date
    assert_includes result.filters.map(&:key), :stuck
  end

  def context_for(params)
    recording = Object.new
    controller = Class.new do
      define_method(:recording_studio_admin_access_recording) { recording }
    end.new
    RecordingStudioAdmin::Context.new(params: params, current_actor: :actor, controller: controller)
  end

  def with_access_allowed(&)
    with_singleton_stub(RecordingStudioAccessible, :authorized?, true, &)
  end
end
