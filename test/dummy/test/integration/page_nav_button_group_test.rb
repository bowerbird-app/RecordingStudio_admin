# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class PageNavButtonGroupTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "page nav button group renders the medium size for every role" do
    sign_in_admin_user
    get "/admin/sections/users", params: { anchor_url: root_url }
    assert_response :success

    view = @controller.view_context
    view.request.env.delete(FlatPack::PageNavRegistryHelper::REQUEST_KEY)
    view.register_page_nav("Publish", "/publish", role: :primary)
    view.register_page_nav("Revise", "/revise", role: :secondary)
    view.register_page_nav("Remove", "/remove", role: :destructive)

    html = view.render(partial: "recording_studio_admin/shared/page_nav")
    fragment = Nokogiri::HTML::DocumentFragment.parse(html)

    {
      "Publish" => :primary,
      "Revise" => :secondary,
      "Remove" => :destructive
    }.each do |label, role|
      link = fragment.css("a").find do |node|
        node.text.strip == label && node["class"].to_s.include?("fp-button")
      end

      assert link, "missing #{role} page nav button"
      assert_includes link["class"], "fp-control-size-md", role.to_s
      refute_includes link["class"], "fp-control-size-sm", role.to_s
      assert_equal "ghost", link["data-fp-style"], role.to_s
    end

    partial = RecordingStudioAdmin::Engine.root.join(
      "app/views/recording_studio_admin/shared/_page_nav.html.erb"
    ).read
    %w[primary secondary destructive].each do |role|
      assert_includes partial, "#{role}: { style: :ghost, size: :md }", role
    end
  end

  private

  def sign_in_admin_user
    user = User.find_or_create_by!(email: "page-nav-button-group@example.com") do |record|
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
end
