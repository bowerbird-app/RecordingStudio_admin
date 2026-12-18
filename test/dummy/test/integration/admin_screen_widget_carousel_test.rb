# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminScreenWidgetCarouselTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  def sign_in_admin_user
    user = User.find_or_create_by!(email: "admin-screen-carousel@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end

    grant_admin_access_for_test!(recording: admin_root_recording_for_test, actor: user)
    sign_in user
  end

  def sign_in_user_without_admin_access
    user = User.find_or_create_by!(email: "admin-screen-carousel-no-access@example.com") do |record|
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

  test "a screen with six widgets uses one peeking carousel and keeps the page authorized" do
    sign_in_user_without_admin_access

    get "/admin/screens/api_requests"

    assert_response :forbidden
    refute_includes response.body, "flat-pack--carousel"

    sign_in_admin_user

    get "/admin/screens/api_requests", params: { anchor_url: root_url }

    assert_response :success
    carousels = css_select("[data-controller='flat-pack--carousel']")
    assert_equal 1, carousels.size
    carousel = carousels.first
    assert_carousel_track carousel, side_preview: true, controls: true
    assert_equal 6, carousel.css("[data-flat-pack--carousel-target='slide']").size
    frames = carousel.css("turbo-frame[id^='recording-studio-admin-widget-screen-']")
    assert_equal 6, frames.size
    frames.each do |frame|
      assert_includes frame["class"], "h-full"
      assert_includes frame["class"], "min-h-full"
      assert_includes frame["class"], "flex-1"
      refute_includes frame["class"].to_s, "h-[26rem]"
      card = frame.at_css(".fp-card")
      assert_includes card["class"], "h-full"
      assert_includes card["class"], "min-h-28"
      assert_includes card["class"], "flex-1"
    end
    refute_includes response.body, "data-flat-pack--carousel-target=\"indicator\""
    refute_includes response.body, "data-flat-pack--carousel-target=\"counter\""
    assert_equal "Widgets", carousel.at_css("[role='region']")["aria-label"]
  end

  test "one widget skips the peek and the controls, and zero widgets skip the carousel" do
    sign_in_admin_user

    get "/admin/screens/api_errors", params: { anchor_url: root_url }

    assert_response :success
    carousels = css_select("[data-controller='flat-pack--carousel']")
    assert_equal 1, carousels.size
    assert_carousel_track carousels.first, side_preview: false, controls: false
    assert_equal 1, carousels.first.css("[data-flat-pack--carousel-target='slide']").size
    assert_includes carousels.first.at_css("turbo-frame")["class"], "h-full"

    get "/admin/screens/background_jobs", params: { anchor_url: root_url }

    assert_response :success
    assert_select "[data-controller='flat-pack--carousel']", count: 0
    assert_select "turbo-frame[id^='recording-studio-admin-widget-screen-']", count: 0
  end

  test "a three widget row peeks without previous and next buttons" do
    sign_in_admin_user

    get "/admin/screens/users", params: { anchor_url: root_url }

    assert_response :success
    carousels = css_select("[data-controller='flat-pack--carousel']")
    assert_equal 1, carousels.size
    assert_carousel_track carousels.first, side_preview: true, controls: false
    assert_equal 3, carousels.first.css("[data-flat-pack--carousel-target='slide']").size
  end

  test "card widgets stay in their own carousel beside compact widgets" do
    sign_in_admin_user
    original_async_enabled = RecordingStudioAdmin.configuration.async_widgets.enabled

    get "/admin/screens/user_activity", params: { anchor_url: root_url }

    assert_response :success
    carousels = css_select("[data-controller='flat-pack--carousel']")
    assert_equal 2, carousels.size
    compact, card = carousels
    assert_carousel_track compact, side_preview: true, controls: false
    assert_equal 3, compact.css("[data-flat-pack--carousel-target='slide']").size
    compact.css("turbo-frame").each do |frame|
      assert_includes frame["class"], "h-full"
      refute_includes frame["class"].to_s, "h-[26rem]"
    end
    assert_carousel_track card, side_preview: false, controls: false
    assert_equal 1, card.css("[data-flat-pack--carousel-target='slide']").size
    card_frame = card.at_css("turbo-frame")
    assert_includes card_frame["class"], "h-[26rem]"
    assert_includes card_frame["class"], "flex-1"
    refute_includes card_frame["class"], "h-full"

    get "/admin/screens/user_activity/widgets/widgets.user_activity.total_activities", params: {
      anchor_url: root_url,
      widget_view_variant: "__default__",
      widget_render_variant: :compact
    }

    assert_response :success
    frame = css_select("turbo-frame[id^='recording-studio-admin-widget-screen-']").first
    assert_includes frame["class"], "h-full"
    assert_includes frame["class"], "flex-1"
    card = frame.at_css(".fp-card")
    assert_equal "a", card.name
    assert_includes card["class"], "h-full"
    assert_includes card["class"], "min-h-28"
    assert_includes card["class"], "flex-1"
    assert_includes card["href"], "/admin/screens/user_activity?"

    get "/admin/screens/api_requests/widgets/widgets.api_requests.api_activity", params: {
      anchor_url: root_url,
      widget_view_variant: "__default__",
      widget_render_variant: :compact
    }

    assert_response :success
    info_card = css_select(".fp-card").first
    assert info_card.at_css("a[href*='/admin/screens/api_requests']")
    assert info_card.at_css("button[type='button']")

    get "/admin/screens/user_activity/widgets/widgets.user_activity.active_users", params: {
      anchor_url: root_url,
      widget_view_variant: :card,
      widget_render_variant: :card
    }

    assert_response :success
    loaded = css_select("turbo-frame[id^='recording-studio-admin-widget-screen-']").first
    assert_includes loaded["class"], "h-[26rem]"
    refute_includes loaded["class"], "h-full"
    assert_includes response.body, ">Active users<"

    RecordingStudioAdmin.configuration.async_widgets.enabled = false

    get "/admin/screens/api_requests", params: { anchor_url: root_url }

    assert_response :success
    assert_select "turbo-frame[id^='recording-studio-admin-widget-screen-']", count: 0
    slides = css_select("[data-flat-pack--carousel-target='slide']")
    assert_equal 6, slides.size
    slides.each do |slide|
      card_node = slide.at_css(".fp-card")
      assert card_node, "expected a widget card directly in the slide"
      assert_includes card_node["class"], "h-full"
      assert_includes card_node["class"], "min-h-28"
    end
  ensure
    RecordingStudioAdmin.configuration.async_widgets.enabled = original_async_enabled
  end

  test "section pages keep the widget grid" do
    sign_in_admin_user

    get "/admin/sections/root", params: { anchor_url: root_url }

    assert_response :success
    assert_select "[data-controller='flat-pack--carousel']", count: 0
    assert_operator response.body.scan("grid-cols-1 md:grid-cols-2 lg:grid-cols-3").size, :>=, 1
    frames = css_select("turbo-frame[id^='recording-studio-admin-widget-section-']")
    assert frames.any?
    frames.each do |frame|
      assert_includes frame["class"], "block"
      assert_includes frame["class"], "w-full"
      refute_includes frame["class"].to_s, "flex-1"
      refute_includes frame["class"].to_s, "self-stretch"
    end
  end

  private

  def assert_carousel_track(carousel, side_preview:, controls:)
    assert_equal "true", carousel["data-flat-pack--carousel-touch-swipe-value"]
    assert_equal "1", carousel["data-flat-pack--carousel-items-per-view-mobile-value"]
    assert_equal "2", carousel["data-flat-pack--carousel-items-per-view-tablet-value"]
    assert_equal "3", carousel["data-flat-pack--carousel-items-per-view-desktop-value"]
    assert_equal side_preview.to_s, carousel["data-flat-pack--carousel-side-preview-value"]
    assert_includes carousel["class"], "flat-pack-carousel--slide"
    if side_preview
      assert_includes carousel["class"], "flat-pack-carousel--side-preview"
    else
      refute_includes carousel["class"].to_s, "flat-pack-carousel--side-preview"
    end
    assert_includes carousel["style"], "--carousel-bleed: var(--layout-content-inset)"
    assert_includes carousel["style"], "--carousel-per-view-mobile: 1"
    assert_includes carousel["style"], "--carousel-per-view-tablet: 2"
    assert_includes carousel["style"], "--carousel-per-view-desktop: 3"
    viewport = carousel.at_css(".flat-pack-carousel__viewport")
    assert_includes viewport["style"], "calc(100% + 2 * var(--carousel-bleed"
    assert_includes viewport["style"], "touch-action: pan-y"
    control_count = carousel.css(".flat-pack-carousel__control").size
    if controls
      assert_equal 2, control_count
    else
      assert_equal 0, control_count
    end
    assert_nil carousel.at_css("[data-flat-pack--carousel-target='indicator']")
    assert_nil carousel.at_css("[data-flat-pack--carousel-target='counter']")
  end
end
