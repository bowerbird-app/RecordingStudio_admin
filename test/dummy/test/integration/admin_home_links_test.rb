# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminHomeLinksTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "admin home frame breaks out while search and filters stay in the frame" do
    sign_in_admin_user

    get "/admin", params: { anchor_url: root_url }

    assert_response :success
    anchor = "http%3A%2F%2Fwww.example.com%2F"
    home = "/admin/?anchor_url=#{anchor}"
    assert_select "turbo-frame#admin-home[target=?]", "_top"
    assert_select "form[data-turbo-frame=?]", "admin-home"
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", home
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", "#{home}&type=sections"
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", "#{home}&type=screens"
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", "#{home}&type=links"
    assert_select "a[href*='/admin/sections/']" do |links|
      assert links.any?
      links.each { |link| assert_nil link["data-turbo-frame"] }
    end
    assert_select "a[href^='/docs/']" do |links|
      assert links.any?
      links.each { |link| assert_nil link["data-turbo-frame"] }
    end

    get "/admin", params: { q: "install", type: "links", anchor_url: "http://www.example.com/" }

    assert_response :success
    assert_select "turbo-frame#admin-home[target=?]", "_top"
    assert_select "form[data-turbo-frame=?]", "admin-home"
    assert_includes response.body, "Install guide"
    search = "#{home}&q=install"
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", search
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", "#{search}&type=sections"
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", "#{search}&type=screens"
    assert_select "a[data-turbo-frame=?][href=?]", "admin-home", "#{search}&type=links"
  end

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
    assert_select "li[data-key='install_guide']:not([hidden])"
    assert_select "li[data-key='public_api'][hidden]"
    assert_select "li[data-key='jobs']" do |rows|
      assert rows.any?
      rows.each { |row| assert_equal "hidden", row["hidden"] }
    end
    assert_select "li[data-key='root'][data-title='Admin section']" do |rows|
      assert rows.any?
      rows.each { |row| assert_equal "hidden", row["hidden"] }
    end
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
