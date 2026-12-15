# frozen_string_literal: true

require "test_helper"

class WithinFilterColumnTest < Minitest::Test
  WhereRelation = Struct.new(:clauses) do
    def initialize(clauses = [])
      super
    end

    def where(conditions)
      self.class.new(clauses + [conditions])
    end
  end

  LogRelation = Struct.new(:clauses) do
    def initialize(clauses = [])
      super
    end

    def download_log?
      true
    end

    def where(conditions)
      self.class.new(clauses + [conditions])
    end
  end

  module DownloadLogWithin
    def apply(relation, value, context)
      return super unless relation.respond_to?(:download_log?) && relation.download_log?
      return relation if value.nil?

      ids = context.within_catalog_for(@definition).subtree_ids(value)
      relation.where(recording_id: ids)
    end
  end

  def test_apply_matches_id_unless_a_column_is_set
    definition = within_definition
    column_definition = within_definition(column: :recording_id)
    string_definition = within_definition(column: "recording_id")
    context = context_for("9" => %w[9 10])

    assert_equal [{ id: %w[9 10] }], apply(definition, "9", context).clauses
    assert_equal [{ recording_id: %w[9 10] }], apply(column_definition, "9", context).clauses
    assert_equal [{ "recording_id" => %w[9 10] }], apply(string_definition, "9", context).clauses
    assert_empty apply(definition, nil, context).clauses

    plain = Object.new
    assert_same plain, RecordingStudioAdmin::Filters::WithinFilter.new(definition).apply(plain, "9", context)
  end

  def test_normalize_ignores_an_id_outside_the_catalog
    definition = within_definition(column: :recording_id)
    context = context_for("9" => %w[9 10])
    filter = RecordingStudioAdmin::Filters::WithinFilter.new(definition)

    assert_equal "9", filter.normalize({ press_kit: "9" }, context)
    assert_nil filter.normalize({ press_kit: "other" }, context)
    assert_nil filter.normalize({ press_kit: "" }, context)
  end

  def test_within_catalog_narrow_keeps_matching_recordings_on_id
    screen = Class.new(RecordingStudioAdmin::Screen)
    screen.filter :press_kit, type: :within, recordable_type: "PressKit", column: :recording_id
    screen.filter :folder, type: :within, recordable_type: "Folder", column: :recording_id
    context = context_for("9" => %w[9 10], "4" => %w[4])
    context.params[:press_kit] = "9"
    context.params[:folder] = "4"

    narrowed = RecordingStudioAdmin::WithinCatalog.narrow(WhereRelation.new, context, screen)

    assert_equal [{ id: %w[9 10] }, { id: %w[4] }], narrowed.clauses
  end

  def test_a_prepended_apply_still_owns_its_relation
    definition = within_definition
    column_definition = within_definition(column: :id)
    context = context_for("9" => %w[9 10])
    filter_class = Class.new(RecordingStudioAdmin::Filters::WithinFilter)
    filter_class.prepend(DownloadLogWithin)

    log_filter = filter_class.new(definition)
    log_with_column = filter_class.new(column_definition)

    assert_equal [{ recording_id: %w[9 10] }], log_filter.apply(LogRelation.new, "9", context).clauses
    assert_equal [{ recording_id: %w[9 10] }], log_with_column.apply(LogRelation.new, "9", context).clauses
    assert_equal [{ id: %w[9 10] }], log_filter.apply(WhereRelation.new, "9", context).clauses
    assert_equal [{ id: %w[9 10] }], log_with_column.apply(WhereRelation.new, "9", context).clauses
    assert_empty log_filter.apply(LogRelation.new, nil, context).clauses
  end

  private

  def within_definition(column: nil)
    options = { recordable_type: "PressKit" }
    options[:column] = column unless column.nil?
    RecordingStudioAdmin::Definitions::FilterDefinition.new(:press_kit, :within, options)
  end

  def apply(definition, value, context)
    RecordingStudioAdmin::Filters::WithinFilter.new(definition).apply(WhereRelation.new, value, context)
  end

  def context_for(subtrees)
    catalog = Object.new
    catalog.define_singleton_method(:allowed_id) do |raw|
      text = raw.to_s
      text if subtrees.key?(text)
    end
    catalog.define_singleton_method(:subtree_ids) { |selected| subtrees[selected.to_s] || [] }
    context = RecordingStudioAdmin::Context.new(params: {})
    context.define_singleton_method(:within_catalog_for) { |_definition| catalog }
    context
  end
end
