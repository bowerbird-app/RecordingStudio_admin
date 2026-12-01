# frozen_string_literal: true

require "test_helper"

class FilterTest < Minitest::Test
  class RelationDouble
    attr_reader :clauses

    def initialize
      @clauses = []
    end

    def where(clause)
      @clauses << clause
      self
    end
  end

  def test_group_by_allows_only_known_values
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:group_by, :group_by, values: %i[hour day],
                                                                                               default: :day)

    assert_equal :hour, definition.normalize(group_by: "hour")
    assert_equal :day, definition.normalize(group_by: "quarter")
  end

  def test_date_range_ignores_invalid_dates
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:date_range, :date_range, {})
    value = definition.normalize(start_date: "bad", end_date: "2026-06-12")

    assert_nil value.start_date
    assert_equal Date.new(2026, 6, 12), value.end_date
  end

  def test_date_range_uses_last_30_days_default_when_no_params_are_supplied
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :date_range,
      :date_range,
      default: :last_30_days
    )

    with_singleton_stub(Date, :current, Date.new(2026, 6, 12)) do
      value = definition.normalize({})

      assert_equal Date.new(2026, 5, 13), value.start_date
      assert_equal Date.new(2026, 6, 12), value.end_date
      assert_equal :last_30_days, value.preset_key
    end
  end

  def test_date_range_last_4_weeks_preset_covers_today_and_the_previous_27_days
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :date_range,
      :date_range,
      default: :last_4_weeks
    )
    today = Date.new(2026, 9, 8)

    with_singleton_stub(Date, :current, today) do
      value = definition.normalize({})
      preset = definition.normalize(date_range_preset: "last_4_weeks")

      assert_equal today - 27, value.start_date
      assert_equal today, value.end_date
      assert_equal :last_4_weeks, value.preset_key
      assert_equal today - 27, preset.start_date
      assert_equal today, preset.end_date
      assert_equal :last_4_weeks, preset.preset_key
    end
  end

  def test_skip_if_steps_aside_for_any_filter_when_the_context_says_so
    seen = nil
    date_range = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :date_range,
      :date_range,
      field: :completed_at,
      skip_if: lambda { |context|
        seen = context
        context.filter_value(:stuck).to_s == "1"
      }
    )
    select = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :status,
      :select,
      field: :state,
      skip_if: ->(context) { context.filter_value(:paused) }
    )
    applied = false
    custom = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :status,
      :select,
      apply: lambda { |relation, _value, _context|
        applied = true
        relation
      },
      skip_if: ->(context) { context.filter_value(:paused) }
    )
    value = date_range.normalize(start_date: "2026-06-01", end_date: "2026-06-12")
    relation = RelationDouble.new
    context = RecordingStudioAdmin::Context.new
    context.set_filter_value(:stuck, "1")
    context.set_filter_value(:paused, true)

    assert_same relation, date_range.apply(relation, value, context)
    assert_same relation, select.apply(relation, "open", context)
    assert_same relation, custom.apply(relation, "open", context)
    assert_empty relation.clauses
    refute applied
    assert_equal "1", seen.filter_value(:stuck)

    context.set_filter_value(:stuck, nil)
    context.set_filter_value(:paused, false)
    date_range.apply(relation, value, context)
    select.apply(relation, "open", context)
    custom.apply(relation, "open", context)
    assert applied

    assert_equal [
      { completed_at: value.start_date.beginning_of_day.. },
      { completed_at: ..value.end_date.end_of_day },
      { state: "open" }
    ], relation.clauses
  end

  def test_date_range_uses_preset_param_when_dates_are_not_supplied
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :date_range,
      :date_range,
      default: :last_30_days,
      preset_param: :date_range_preset
    )

    with_singleton_stub(Date, :current, Date.new(2026, 6, 12)) do
      value = definition.normalize(date_range_preset: "yesterday")

      assert_equal Date.new(2026, 6, 11), value.start_date
      assert_equal Date.new(2026, 6, 11), value.end_date
      assert_equal :yesterday, value.preset_key
    end
  end

  def test_date_range_applies_start_and_end_bounds_to_relation
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:created_at, :date_range, field: :occurred_at)
    value = definition.normalize(start_date: "2026-06-01", end_date: "2026-06-12")
    relation = RelationDouble.new

    definition.apply(relation, value, nil)

    assert_equal 2, relation.clauses.size
    assert_equal({ occurred_at: value.start_date.beginning_of_day.. }, relation.clauses.first)
    assert_equal({ occurred_at: ..value.end_date.end_of_day }, relation.clauses.last)
  end

  def test_select_filter_rejects_undeclared_options
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:status, :select, options: %w[open closed])

    assert_equal "open", definition.normalize(status: "open")
    assert_nil definition.normalize(status: "deleted")
  end

  def test_select_filter_uses_default_when_param_is_absent
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :status,
      :select,
      options: %w[open closed],
      default: :open
    )
    open_ended = RecordingStudioAdmin::Definitions::FilterDefinition.new(:query, :select, default: "recent")
    value = definition.normalize({})

    assert_instance_of String, value
    assert_equal "open", value
    assert_equal "open", definition.normalize(ActiveSupport::HashWithIndifferentAccess.new)
    assert_equal "closed", definition.normalize("status" => "closed")
    assert_equal "recent", open_ended.normalize({})
  end

  def test_select_filter_blank_param_means_all
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :status,
      :select,
      options: %w[open closed],
      default: "open"
    )

    assert_nil definition.normalize(status: "")
    assert_nil definition.normalize("status" => "")
    assert_nil definition.normalize(ActiveSupport::HashWithIndifferentAccess.new(status: ""))
    assert_nil definition.normalize(status: "archived")
  end

  def test_select_filter_ignores_an_invalid_default
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :status,
      :select,
      options: %w[open closed],
      default: "archived"
    )
    blank_default = RecordingStudioAdmin::Definitions::FilterDefinition.new(:status, :select, default: "")

    assert_nil definition.normalize({})
    assert_equal "open", definition.normalize(status: "open")
    assert_nil blank_default.normalize({})
  end

  def test_select_filter_without_default_is_unchanged
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:status, :select, options: %w[open closed])

    assert_nil definition.normalize({})
    assert_nil definition.normalize(status: "")
    assert_nil definition.normalize("status" => "")
    assert_equal "open", definition.normalize(status: "open")
    assert_equal "open", definition.normalize("status" => "open")
    assert_nil definition.normalize(status: "deleted")
  end

  def test_select_filter_apply_uses_custom_callback_and_default_where_fallback
    custom_relation = Object.new
    custom_result = [:scoped]
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(
      :status,
      :select,
      apply: ->(relation, value, context) { [relation, value, context, custom_result] }
    )

    assert_equal [custom_relation, "open", :ctx, custom_result], definition.apply(custom_relation, "open", :ctx)

    relation = RelationDouble.new
    default_definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:status, :select, field: :state)

    assert_same relation, default_definition.apply(relation, "closed", nil)
    assert_equal [{ state: "closed" }], relation.clauses
  end

  def test_choice_label_defaults_match_humanized_plain_values
    definition = RecordingStudioAdmin::Definitions::FilterDefinition

    assert_equal "Queued root", definition.choice_label("queued_root")
    assert_equal "Queued root", definition.choice_label("queued_root", humanize: true)
    assert_equal "", definition.choice_label("")
    assert_equal "Field notes", definition.choice_label({ value: "folder", label: "Field notes" })
  end

  def test_choice_label_keeps_raw_text_when_humanize_is_false
    definition = RecordingStudioAdmin::Definitions::FilterDefinition

    assert_equal "queued_root", definition.choice_label("queued_root", humanize: false)
    assert_equal "Field notes", definition.choice_label({ value: "queued_root", label: "Field notes" }, humanize: false)
  end

  def test_choice_label_uses_blank_label_for_empty_entries
    definition = RecordingStudioAdmin::Definitions::FilterDefinition

    assert_equal "All roots", definition.choice_label("", blank_label: "All roots")
    assert_equal "queued_root", definition.choice_label("queued_root", humanize: false, blank_label: "All roots")
    assert_equal "Queued root", definition.choice_label("queued_root", blank_label: "All roots")
  end

  def test_select_filter_stores_blank_label_and_humanize_options
    screen = Class.new(RecordingStudioAdmin::Screen)
    screen.filter :root_type, options: %w[queued_root Folder], blank_label: "All root types",
                              humanize_options: false

    filter = screen.filters.first

    assert_equal "All root types", filter.options[:blank_label]
    assert_equal false, filter.options[:humanize_options]
    assert_equal %w[queued_root Folder], filter.options[:options]
  end

  def test_select_filter_apply_returns_relation_unchanged_without_value_or_where_support
    definition = RecordingStudioAdmin::Definitions::FilterDefinition.new(:status, :select, {})
    relation = Object.new

    assert_same relation, definition.apply(relation, nil, nil)
    assert_same relation, definition.apply(relation, "open", nil)
  end
end
