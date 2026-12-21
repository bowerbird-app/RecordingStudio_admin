# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class InlineScreenTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "a workspace member sees the screen on the host page without admin chrome" do
    user = sign_in_workspace_user
    workspace_root = switch_to_workspace!(user)
    seed_workspace_content!(workspace_root, actor: user)

    get library_stats_path

    assert_response :success
    assert_select "title", "What's inside"
    assert_select "h1", text: "What's inside"
    assert_includes response.body, "Folders and pages in this workspace."
    assert_select "a", text: "Home"
    assert_select "a", text: "Stats"
    refute_includes response.body, "Review folders, pages, and recording activity for the current workspace"
    refute_includes response.body, "flat-pack-page-nav"
    assert_includes response.body, 'id="screen-filters"'
    assert_includes response.body, 'id="screen-chart" src="/library/stats'
    assert_includes response.body, 'id="screen-table" src="/library/stats'
    refute_includes response.body, 'id="screen-chart" src="/admin/screens'
    refute_includes response.body, 'id="screen-table" src="/admin/screens'
    refute_includes response.body, 'action="/admin/screens'
    refute_includes response.body, "/library/stats/chart"
    refute_includes response.body, "/library/stats/table"
    assert_includes response.body, "recording-studio-admin--screen-filters"
    assert_includes response.body, 'action="/library/stats"'
    assert_includes response.body, "Total items"
    assert_select "turbo-frame[id^='recording-studio-admin-widget-screen-']", count: 0
    assert_select "[href^='/admin/screens']", count: 0
    refute_match(%r{href=["']/admin/screens}, response.body)

    get "/admin"

    assert_response :forbidden
  end

  test "turbo frame requests stay on the host path" do
    user = sign_in_workspace_user(email: "inline-screen-frames@example.com")
    workspace_root = switch_to_workspace!(user)
    seed_workspace_content!(workspace_root, actor: user)

    get library_stats_path, headers: { "Turbo-Frame" => "screen-chart" }

    assert_response :success
    assert_includes response.body, '<turbo-frame id="screen-chart">'
    assert_includes response.body, "Content created over time"
    assert_includes response.body, 'data-controller="flat-pack--chart"'
    refute_includes response.body, "What&#39;s inside"
    refute_includes response.body, 'id="screen-table"'

    get library_stats_path, headers: { "Turbo-Frame" => "screen-table" }

    assert_response :success
    assert_includes response.body, '<turbo-frame id="screen-table">'
    assert_includes response.body, "Inline Analytics"
    assert_includes response.body, "Inline Notes"
    assert_includes response.body, ">Folder<"
    assert_includes response.body, ">Page<"
    assert_includes response.body, 'id="screen-table-count" src="/library/stats'
    refute_includes response.body, "/admin/screens/workspace_stats/table_count"
    refute_includes response.body, "What&#39;s inside"

    get library_stats_path, headers: { "Turbo-Frame" => "screen-table-count" }

    assert_response :success
    assert_includes response.body, '<turbo-frame id="screen-table-count">'
    assert_includes response.body, "2 rows"

    get library_stats_path, headers: { "Turbo-Frame" => "screen-filters" }

    assert_response :success
    assert_includes response.body, '<turbo-frame id="screen-filters">'
    assert_includes response.body, "recording-studio-admin--screen-filters"
    assert_includes response.body, 'action="/library/stats"'
    refute_includes response.body, "What&#39;s inside"

    get library_stats_path, headers: { "Turbo-Frame" => "host-main" }

    assert_response :success
    assert_includes response.body, "What&#39;s inside"
    assert_includes response.body, 'id="screen-filters"'
    refute_includes response.body, '<turbo-frame id="screen-table">'
    assert_select "h1", text: "What's inside"

    get library_stats_path, headers: { "X-Requested-With" => "XMLHttpRequest" }

    assert_response :success
    assert_includes response.body, "What&#39;s inside"
    assert_select "h1", text: "What's inside"
  end

  test "a signed-in user without workspace access cannot open the host screen" do
    user = User.find_or_create_by!(email: "inline-screen-no-workspace@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    sign_in user

    get library_stats_path

    assert_response :forbidden
  end

  private

  def sign_in_workspace_user(email: "inline-screen-workspace@example.com")
    user = User.find_or_create_by!(email: email) do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    sign_in user
    user
  end

  def switch_to_workspace!(user)
    workspace = Workspace.create!(name: "Inline Screen Workspace #{user.email}")
    workspace_root = create_root_recording_for_test!(workspace)
    grant_admin_access_for_test!(recording: workspace_root, actor: user, role: :edit)

    patch "/recording_studio_root_switchable/v1/root_switch", params: {
      scope: "all_workspaces",
      root_switch: {
        root_recording_id: workspace_root.id,
        return_to: "/"
      }
    }
    follow_redirect!

    workspace_root
  end

  def seed_workspace_content!(workspace_root, actor:)
    folder = Folder.create!(name: "Inline Analytics")
    folder_recording = record_child_for_test!(
      recordable: folder,
      root_recording: workspace_root,
      parent_recording: workspace_root,
      actor: actor,
      created_at: 2.days.ago
    )
    page = Page.create!(title: "Inline Notes")
    record_child_for_test!(
      recordable: page,
      root_recording: workspace_root,
      parent_recording: folder_recording,
      actor: actor,
      created_at: 1.day.ago
    )
  end

  def record_child_for_test!(recordable:, root_recording:, parent_recording:, actor:, created_at:)
    previous_actor = Current.actor
    Current.actor = actor

    recording = RecordingStudio::Recording.kept.find_by(
      root_recording: root_recording,
      parent_recording: parent_recording,
      recordable: recordable
    ) || RecordingStudio.record!(
      action: "created",
      recordable: recordable,
      root_recording: root_recording,
      parent_recording: parent_recording,
      actor: actor
    ).recording

    recordable.class.where(id: recordable.id).update_all(created_at: created_at, updated_at: created_at)
    recording.update_columns(created_at: created_at, updated_at: created_at)
    recording
  ensure
    Current.actor = previous_actor
  end
end
