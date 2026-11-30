# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminHomeLinksTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "admin home lists registered links and leaves a hidden link off the page" do
    sign_in_admin_user

    get "/admin", params: { anchor_url: root_url }

    assert_response :success
    assert_includes response.body, "Admin home"
    assert_includes response.body, "Find a shortcut, or open a section."
    assert_includes response.body, "Install guide"
    assert_includes response.body, "How to mount admin in a host app"
    assert_includes response.body, "Public API"
    assert_includes response.body, "Methods a host can call"
    refute_includes response.body, ">Reference<"
    assert_includes response.body, 'href="/docs/install'
    assert_includes response.body, 'href="/docs/methods'
    assert_includes response.body, "Admin section"
    refute_includes response.body, "Hidden billing"
    refute_includes response.body, "/billing"
  end

  test "a search query includes a matching link in the links group" do
    sign_in_admin_user

    get "/admin", params: { q: "install", anchor_url: root_url }

    assert_response :success
    assert_includes response.body, "Install guide"
    assert_includes response.body, ">Link<"
    assert_includes response.body, 'href="/admin/?anchor_url=http%3A%2F%2Fwww.example.com%2F&amp;q=install&amp;type=links"'
    refute_includes response.body, ">Reference<"
    refute_includes response.body, "Public API"
    refute_includes response.body, "Jobs"
    refute_includes response.body, "Admin section"
    refute_includes response.body, 'href="/admin/sections/jobs'
    refute_includes response.body, "Hidden billing"
    refute_match(%r{<h3[^>]*class="[^"]*fp-heading}, response.body)
  end

  test "sections path renders the same admin home" do
    sign_in_admin_user

    get "/admin/sections"

    assert_response :success
    assert_includes response.body, "Admin home"
    assert_includes response.body, "Install guide"
    assert_includes response.body, "Public API"
    refute_includes response.body, "Hidden billing"
  end

  test "an unauthorized actor cannot open the admin home" do
    sign_in_user_without_admin_access

    get "/admin"

    assert_response :forbidden
    refute_includes response.body, "Install guide"

    get "/admin/sections", params: { q: "install" }

    assert_response :forbidden
    refute_includes response.body, "Admin home"
  end

  private

  def sign_in_admin_user
    user = User.find_or_create_by!(email: "admin-home-links@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end

    grant_admin_access_for_test!(recording: admin_root_recording_for_test, actor: user)
    sign_in user
  end

  def sign_in_user_without_admin_access
    user = User.find_or_create_by!(email: "admin-home-links-no-access@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end

    admin_root_recording_for_test
    sign_in user
  end

  def admin_root_recording_for_test
    admin_root = AdminRoot.find_or_create_by!(name: "Admin")
    create_root_recording_for_test!(admin_root)
  end
end
