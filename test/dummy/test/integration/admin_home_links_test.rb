# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminHomeLinksTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "admin home frame breaks out while search and filters stay in the frame" do
    sign_in_admin_user

    get "/admin/menu", params: { anchor_url: root_url }

    assert_response :success
    assert_select "turbo-frame#admin-home[target=?]", "_top"
    assert_select "form[data-turbo-frame=?]", "admin-home" do
      assert_select "input[name=q][aria-label=Search]"
      assert_select "select[name=type][aria-label=Filter]"
      assert_select "option[value=all]", text: "All"
      assert_select "option[value=sections]", text: "Sections"
      assert_select "option[value=screens]", text: "Screens"
      assert_select "option[value=links]", text: "Links"
    end
    refute_select "a[data-turbo-frame=admin-home]"
    assert_select "a[href*='/admin/sections/']" do |links|
      assert links.any?
      links.each { |link| assert_equal "_top", link["data-turbo-frame"] }
    end
    assert_select "a[href^='/docs/']" do |links|
      assert links.any?
      links.each { |link| assert_equal "_top", link["data-turbo-frame"] }
    end

    get "/admin/menu", params: { q: "install", type: "links", anchor_url: "http://www.example.com/" }

    assert_response :success
    assert_select "turbo-frame#admin-home[target=?]", "_top"
    assert_select "form[data-turbo-frame=?]", "admin-home" do
      assert_select "input[name=q][value=install]"
      assert_select "select[name=type] option[value=links][selected]", text: "Links"
    end
    assert_includes response.body, "Install guide"
  end

  test "admin home lists registered links and leaves a hidden link off the page" do
    sign_in_admin_user

    get "/admin/menu", params: { anchor_url: root_url }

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

    get "/admin/menu", params: { q: "install", anchor_url: root_url }

    assert_response :success
    assert_includes response.body, "Install guide"
    assert_includes response.body, ">Link<"
    assert_select "form[data-turbo-frame=admin-home] input[name=q][value=install]"
    assert_select "select[name=type] option[value=links]", text: "Links"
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

  test "a plain admin-home frame keeps the full page response" do
    sign_in_admin_user

    get "/admin/menu", headers: { "Turbo-Frame" => "admin-home" }, params: { anchor_url: root_url }

    assert_response :success
    assert_includes response.body, "flat-pack-page-nav"
    assert_includes response.body, 'data-recording-studio-default-layout="true"'
    assert_select "turbo-frame#admin-home[target=?]", "_top"
    assert_select "form[data-turbo-frame=?]", "admin-home"
    assert_select "turbo-frame#admin-home a[data-turbo-frame=?]", "_top"
    refute_select "[data-fp-screen]"
  end

  test "a navigable modal frame renders the menu without the page shell" do
    sign_in_admin_user

    get "/admin/menu", headers: { "Turbo-Frame" => "admin-menu-screen" }, params: { q: "install", anchor_url: root_url }

    assert_response :success
    refute_includes response.body, "flat-pack-page-nav"
    refute_includes response.body, 'data-recording-studio-default-layout="true"'
    refute_includes response.body, "Find a shortcut, or open a section."
    refute_select "turbo-frame#admin-home"
    assert_select "turbo-frame#admin-menu-screen" do
      assert_select "[data-fp-screen][data-title=?]", "Admin home"
      assert_select "form[method=get][data-turbo-frame=?]", "admin-menu-screen" do
        assert_select "input[name=q][value=install]"
      end
      assert_select "a[href*='/docs/install'][data-turbo-frame=?]", "_top"
      assert_select "li[data-key='install_guide']:not([hidden])"
      assert_select "li[data-key='public_api'][hidden]"
    end

    get "/admin/sections", headers: { "Turbo-Frame" => "staff-tools-screen" }

    assert_response :success
    assert_select "turbo-frame#staff-tools-screen [data-fp-screen][data-title=?]", "Admin home"
    assert_select "form[method=get][data-turbo-frame=?]", "staff-tools-screen"
    assert_select "a[data-turbo-frame=?]", "_top"
    refute_includes response.body, "flat-pack-page-nav"
  end

  test "a navigable frame id flatpack would reject keeps the full page" do
    sign_in_admin_user

    get "/admin/menu", headers: { "Turbo-Frame" => "9menu-screen" }

    assert_response :success
    assert_select "turbo-frame#admin-home[target=?]", "_top"
    assert_includes response.body, "flat-pack-page-nav"
    refute_select "turbo-frame#9menu-screen"
  end

  test "admin home Menu opens the menu in a navigable modal" do
    sign_in_admin_user

    get "/admin"

    assert_response :success
    assert_select "button[data-modal-id=admin-menu]", text: "Menu"
    refute_select "a[href='/admin/menu']", text: "Menu"
    assert_select "#admin-menu[data-controller*='flat-pack--navigable']"
    assert_select "#admin-menu .fp-modal-overlay-min.items-start"
    assert_select "turbo-frame#admin-menu-screen[src='/admin/menu']"
    assert_select "#admin-menu .flat-pack-modal__body[style]" do |bodies|
      style = bodies.first["style"].to_s
      assert_includes style, "--flatpack-modal-body-height: min(65vh, 36rem)"
      assert_includes style, "height: var(--flatpack-modal-body-height)"
    end
  end

  test "an unauthorized actor cannot open the admin home" do
    sign_in_user_without_admin_access

    get "/admin"

    assert_response :forbidden
    refute_includes response.body, "Install guide"

    get "/admin/sections", params: { q: "install" }

    assert_response :forbidden
    refute_includes response.body, "Admin home"

    get "/admin", headers: { "Turbo-Frame" => "admin-menu-screen" }

    assert_response :forbidden
    refute_includes response.body, "Install guide"
    refute_includes response.body, "data-fp-screen"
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
