# frozen_string_literal: true

require "test_helper"

VIEW_SUMMARY_ACTIONS = [
  "matched by id",
  "matched by recording",
  "previous recording",
  "previous id",
  "notes recording",
  "folder id"
].freeze

class ViewSummariesColumnScreen < RecordingStudioAdmin::Screen
  key "view_summaries_column"
  title "Views"
  query { |_context| RecordingStudio::Event.where(action: VIEW_SUMMARY_ACTIONS) }
  filter :date_range, field: :occurred_at
  filter :folder, type: :within, recordable_type: "Folder", column: :recording_id
  filter :sheet, type: :within, recordable_type: "Page", column: "recording_id"

  summary do
    label "Views"
  end

  table do
    column :action, sortable: false
  end
end

class ViewSummariesIdScreen < RecordingStudioAdmin::Screen
  key "view_summaries_id"
  title "Views"
  query { |_context| RecordingStudio::Event.where(action: VIEW_SUMMARY_ACTIONS) }
  filter :date_range, field: :occurred_at
  filter :folder, type: :within, recordable_type: "Folder"
  filter :sheet, type: :within, recordable_type: "Page"

  summary do
    label "Views"
  end

  table do
    column :action, sortable: false
  end
end

class WithinFilterColumnTest < ActiveSupport::TestCase
  include DummyAccessTestHelpers

  setup do
    @previous_zone = Time.zone
    Time.zone = "UTC"
    @current_on = Time.utc(2026, 9, 4, 12)
    @previous_on = Time.utc(2026, 8, 28, 12)
    @user = User.find_or_create_by!(email: "within-column@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    build_library
    insert_summaries
    RecordingStudioAdmin.register_screen(ViewSummariesColumnScreen)
    RecordingStudioAdmin.register_screen(ViewSummariesIdScreen)
  end

  teardown do
    RecordingStudioAdmin.registry.screens.delete("view_summaries_column")
    RecordingStudioAdmin.registry.screens.delete("view_summaries_id")
    Time.zone = @previous_zone
  end

  test "column narrows the table summary and previous count by recording id" do
    result = resolve("view_summaries_column", sheet: @clip_page.id)

    assert_equal ["matched by recording"], labels(result)
    assert_equal 1, result.summary.value
    assert_equal 1, result.query_result.count
    assert_equal 1, result.table.result.total_count
    assert_equal 1, result.query_result.previous_count
  end

  test "without a column within still matches id" do
    result = resolve("view_summaries_id", sheet: @clip_page.id)

    assert_equal ["matched by id"], labels(result)
    assert_equal 1, result.summary.value
    assert_equal 1, result.query_result.count
    assert_equal 1, result.table.result.total_count
    assert_equal 0, result.query_result.previous_count
  end

  test "several within filters intersect" do
    both = resolve("view_summaries_column", folder: @clips_folder.id, sheet: @clip_page.id)
    empty = resolve("view_summaries_column", folder: @clips_folder.id, sheet: @notes_page.id)
    folder_only = resolve("view_summaries_column", folder: @clips_folder.id)
    ids = resolve("view_summaries_id", folder: @clips_folder.id, sheet: @clip_page.id)
    folder_ids = resolve("view_summaries_id", folder: @clips_folder.id)

    assert_equal ["matched by recording"], labels(both)
    assert_equal 1, both.summary.value
    assert_equal 1, both.query_result.previous_count
    assert_empty labels(empty)
    assert_equal 0, empty.summary.value
    assert_equal 0, empty.query_result.previous_count
    assert_equal 0, empty.table.result.total_count
    assert_equal ["matched by recording"], labels(folder_only)
    assert_equal 1, folder_only.query_result.previous_count
    assert_equal ["matched by id"], labels(ids)
    assert_equal 1, ids.summary.value
    assert_equal 0, ids.query_result.previous_count
    assert_equal ["folder id", "matched by id"], labels(folder_ids)
    assert_equal 2, folder_ids.summary.value
    assert_equal 0, folder_ids.query_result.previous_count
  end

  test "an out of catalog id is ignored" do
    open = resolve("view_summaries_column", {})
    unknown = resolve("view_summaries_column", sheet: @zephyr_page.id, folder: SecureRandom.uuid)
    kept = resolve("view_summaries_column", sheet: @clip_page.id, folder: @zephyr_folder.id)
    open_ids = resolve("view_summaries_id", sheet: @zephyr_page.id)

    assert_equal labels(open), labels(unknown)
    assert_equal open.summary.value, unknown.summary.value
    assert_equal open.query_result.previous_count, unknown.query_result.previous_count
    assert_equal ["matched by recording"], labels(kept)
    assert_equal 1, kept.query_result.previous_count
    assert_equal labels(open), labels(open_ids)
    assert_equal 4, open.summary.value
    assert_equal 2, open.query_result.previous_count
  end

  private

  def resolve(key, params)
    RecordingStudioAdmin.resolve_screen(
      key: key,
      context: context_for(dates.merge(params)),
      resolve_widgets: false,
      resolve_chart: false
    )
  end

  def dates
    { start_date: "2026-09-01", end_date: "2026-09-08" }
  end

  def labels(result)
    result.table.rows.map(&:action).sort
  end

  def context_for(params)
    access = @atlas_folder
    root = @root
    surface = RecordingStudioAdmin::Surface.new("within_column")
    surface.access_recording_resolver = ->(_context) { access }
    surface.current_root_recording_resolver = ->(_context) { root }
    RecordingStudioAdmin::Context.new(params: params, current_actor: @user, surface: surface)
  end

  def build_library
    token = SecureRandom.hex(4)
    workspace = Workspace.create!(name: "Views #{token}")
    @root = create_root_recording_for_test!(workspace)
    grant_admin_access_for_test!(recording: @root, actor: @user)
    @atlas_folder = record_child!(Folder.create!(name: "Atlas #{token}"), @root)
    @clips_folder = record_child!(Folder.create!(name: "Clips #{token}"), @atlas_folder)
    @clip_page = record_child!(Page.create!(title: "Clip #{token}"), @clips_folder)
    @notes_page = record_child!(Page.create!(title: "Notes #{token}"), @atlas_folder)
    @zephyr_folder = record_child!(Folder.create!(name: "Zephyr #{token}"), @root)
    @zephyr_page = record_child!(Page.create!(title: "Zephyr #{token}"), @zephyr_folder)
  end

  def insert_summaries
    summary!("matched by id", recording: @zephyr_page, id: @clip_page.id, viewed_on: @current_on)
    summary!("matched by recording", recording: @clip_page, viewed_on: @current_on)
    summary!("previous recording", recording: @clip_page, viewed_on: @previous_on)
    summary!("previous id", recording: @zephyr_page, id: @notes_page.id, viewed_on: @previous_on)
    summary!("notes recording", recording: @notes_page, viewed_on: @current_on)
    summary!("folder id", recording: @zephyr_page, id: @clips_folder.id, viewed_on: @current_on)
  end

  def summary!(action, recording:, viewed_on:, id: nil)
    attributes = {
      action: action,
      recording: recording,
      recordable: recording.recordable,
      root_recording: @root,
      occurred_at: viewed_on,
      actor: @user
    }
    attributes[:id] = id if id
    RecordingStudio::Event.create!(attributes)
  end

  def record_child!(recordable, parent)
    previous_actor = Current.actor
    Current.actor = @user
    RecordingStudio.record!(
      action: "created",
      recordable: recordable,
      root_recording: @root,
      parent_recording: parent,
      actor: @user
    ).recording
  ensure
    Current.actor = previous_actor
  end
end
