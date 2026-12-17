# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

# Literal-English render assertions for wave-2 controller/JS copy.
# Strengthens thin key-only locale checks with real page output.
class AdminI18nRenderTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  def sign_in_admin_user
    user = User.find_or_create_by!(email: "admin-i18n-render@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end

    grant_admin_access_for_test!(recording: admin_root_recording_for_test, actor: user)
    sign_in user
  end

  def admin_root_recording_for_test
    admin_root = AdminRoot.find_or_create_by!(name: "Admin")
    create_root_recording_for_test!(admin_root)
  end

  test "a search renders flat English type badges and hides sections that do not match" do
    sign_in_admin_user

    get "/admin/sections", params: { anchor_url: root_url, q: "user" }

    assert_response :success
    assert_includes response.body, "Sections"
    assert_includes response.body, "Screens"
    assert_includes response.body, "Links"
    refute_includes response.body, "In Users"
    assert_select "li[data-key='jobs']" do |rows|
      assert rows.any?
      rows.each { |row| assert_equal "hidden", row["hidden"] }
    end
    assert_includes response.body, "Admin home"
    assert_includes response.body, "Search sections, screens, and links"
    assert_includes response.body, ">Screen<"
    assert_includes response.body, ">Section<"
  end

  test "screen filters pass date preset labels as JSON with English literals" do
    sign_in_admin_user

    get "/admin/screens/api_requests", params: { anchor_url: root_url }

    assert_response :success
    assert_includes response.body, "flat-pack--flatpack-date-picker-preset-labels-value"
    assert_includes response.body, 'today&quot;:&quot;Today&quot;'
    assert_includes response.body, 'yesterday&quot;:&quot;Yesterday&quot;'
    assert_includes response.body, 'last_3_days&quot;:&quot;Last 3 days&quot;'
    assert_includes response.body, 'this_week&quot;:&quot;This week&quot;'
    assert_includes response.body, 'last_week&quot;:&quot;Last week&quot;'
    assert_includes response.body, 'this_month&quot;:&quot;This month&quot;'
    assert_includes response.body, 'last_month&quot;:&quot;Last month&quot;'
    assert_includes response.body, 'this_year&quot;:&quot;This year&quot;'
    # Boot-order host override covers last_year; other presets stay gem English.
    assert_includes response.body, "Filters"
  end

  test "english chrome on sections index and screen table stays literal" do
    sign_in_admin_user

    get "/admin/sections", params: { anchor_url: root_url }

    assert_response :success
    assert_includes response.body, "Admin home"
    assert_includes response.body, "Find a shortcut, or open a section."
    assert_includes response.body, "Search sections, screens, and links"

    get "/admin/screens/api_requests/table", params: { anchor_url: root_url },
                                            headers: { "Turbo-Frame" => "screen-table" }

    assert_response :success
    assert_includes response.body, "Columns"
    assert_includes response.body, "Choose table columns"
    assert_includes response.body, "Table columns"
    assert_includes response.body, "Reset"
    assert_includes response.body, "Apply"
  end
end
