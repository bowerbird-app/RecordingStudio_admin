# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminHomeSearchTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "home returns 401 without a session and does not embed admin items" do
    get "/admin", xhr: true

    assert_response :unauthorized
    refute_includes response.body, "Install guide"
    refute_includes response.body, "data-search-text"
    refute_includes response.body, "Most common errors"
  end

  test "home returns 403 without access and when Accessible denies the actor" do
    sign_in_user("admin-home-search-no-access@example.com")

    get "/admin"

    assert_response :forbidden
    refute_includes response.body, "Install guide"
    refute_includes response.body, "data-search-text"

    sign_in_admin("admin-home-search-denied@example.com")
    RecordingStudioAccessible.stub(:authorized?, ->(*_args, **_kwargs) { false }) do
      get "/admin"
    end

    assert_response :forbidden
    refute_includes response.body, "Install guide"
    refute_includes response.body, "Admin section"
  end

  test "an allowed actor gets every accessible item embedded and the server query still filters" do
    sign_in_admin("admin-home-search-allowed@example.com")

    get "/admin/menu", params: { anchor_url: root_url }

    assert_response :success
    assert_select "form[method=get][data-turbo-frame=admin-home] input[name='q'][aria-label='Search']"
    assert_select "form[method=get] .fp-search.fp-search--with-trailing.max-w-none"
    assert_select ".fp-search__trailing > select[name=type][aria-label=Filter]"
    assert_select "select[name=type] option[value=all][selected]", text: "All"
    assert_select "select[name=type] option[value=sections]", text: "Sections"
    assert_select "select[name=type] option[value=screens]", text: "Screens"
    assert_select "select[name=type] option[value=links]", text: "Links"
    refute_select ".fp-search [role=listbox]"
    refute_select "input[name=type]"
    refute_select "[data-recording-studio-admin--home-search-target=typeButton]"
    assert_select "[aria-live=polite]"
    assert_select "li[data-key='install_guide'][data-type='link'][data-title='Install guide']:not([hidden])"
    assert_select "li[data-key='install_guide'][data-search-text]"
    assert_select "li[data-key='most_common_errors'][data-type='screen'][hidden]"
    assert_select "li[data-key='users'][data-type='section']:not([hidden])"
    refute_includes response.body, "Hidden billing"
    refute_includes response.body, "/billing"

    get "/admin/sections", params: { q: "install", type: "links", anchor_url: root_url }

    assert_response :success
    visible = css_select("li[data-recording-studio-admin--home-search-target='item']:not([hidden])")
    assert_equal ["install_guide"], visible.map { |row| row["data-key"] }
    assert_equal "link", visible.first["data-type"]
    assert_includes visible.first["data-search-text"], "install"
    assert_select "li[data-key='public_api'][hidden]"
    assert_select "li[data-key='most_common_errors'][hidden]"
    assert_select "input[name='q'][value='install'][aria-label='Search']"
    assert_select "select[name=type] option[value=links][selected]", text: "Links"
    refute_select "input[name=type]"
  end

  test "a workspace home leaves site items out of the page and embeds in-scope rows" do
    user = sign_in_user("admin-home-search-workspace@example.com")
    workspace = Workspace.create!(name: "Home Search Workspace")
    workspace_root = create_root_recording_for_test!(workspace)
    grant_admin_access_for_test!(recording: workspace_root, actor: user)
    switch_to_workspace_root!(workspace_root)

    get "/stats/menu"

    assert_response :success
    assert_select "li[data-key='stats'][data-type='section']:not([hidden])"
    assert_select "li[data-key='library'][data-type='screen'][hidden]"
    assert_select "li[data-key='install_guide']:not([hidden])"
    refute_includes response.body, "Manage users and review access activity"
    refute_includes response.body, "Monitor background job throughput and failures"
    refute_includes response.body, "Most common errors"
    refute_includes response.body, "Hidden billing"
    refute_includes response.body, 'data-key="users"'
    refute_includes response.body, 'data-key="jobs"'
    refute_includes response.body, 'data-key="most_common_errors"'
  end

  private

  def sign_in_user(email)
    user = User.find_or_create_by!(email: email) do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    sign_in user
    user
  end

  def sign_in_admin(email)
    user = sign_in_user(email)
    grant_admin_access_for_test!(recording: admin_root_recording, actor: user)
    user
  end

  def admin_root_recording
    admin_root = AdminRoot.find_or_create_by!(name: "Admin")
    create_root_recording_for_test!(admin_root)
  end

  def switch_to_workspace_root!(workspace_root_recording)
    patch "/recording_studio_root_switchable/v1/root_switch", params: {
      scope: "all_workspaces",
      root_switch: {
        root_recording_id: workspace_root_recording.id,
        return_to: "/"
      }
    }
    follow_redirect!
  end
end
