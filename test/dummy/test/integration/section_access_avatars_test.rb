# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class SectionAccessAvatarsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  test "a section page shows access avatars by default" do
    sign_in_admin_user

    get "/admin/sections/users", params: { anchor_url: root_url }

    assert_response :success
    assert_equal true, AdminScreens::UsersSection.access_avatars
    assert_includes response.body, access_path
  end

  test "a section page hides access avatars and add access when access_avatars is false" do
    sign_in_admin_user

    get "/admin/sections/jobs", params: { anchor_url: root_url }

    assert_response :success
    assert_equal false, AdminScreens::JobsSection.access_avatars
    assert_includes response.body, "Jobs"
    assert_includes response.body, "View background jobs"
    refute_includes response.body, access_path
    refute_includes response.body, ">+ Access<"
  end

  test "a section with access avatars hidden stays admin only" do
    sign_in_user_without_admin_access

    get "/admin/sections/jobs", params: { anchor_url: root_url }

    assert_response :forbidden
    refute_includes response.body, "View background jobs"
  end

  private

  def access_path
    "/admin/access/recordings/#{admin_root_recording_for_test.id}/accesses"
  end

  def sign_in_admin_user
    user = User.find_or_create_by!(email: "section-access-avatars@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end

    grant_admin_access_for_test!(recording: admin_root_recording_for_test, actor: user)
    sign_in user
  end

  def sign_in_user_without_admin_access
    user = User.find_or_create_by!(email: "section-access-avatars-no-access@example.com") do |record|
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
