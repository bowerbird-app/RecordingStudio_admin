# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminHomeWidgetsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include DummyAccessTestHelpers

  setup do
    @previous_defaults = RecordingStudioAdmin.configuration.default_home_widgets
  end

  teardown do
    RecordingStudioAdmin.configuration.default_home_widgets = @previous_defaults
  end

  test "home shows an empty state and the menu link until a widget is saved" do
    sign_in_with_role(:edit)

    get "/admin"

    assert_response :success
    assert_includes response.body, "Nothing on the home yet."
    assert_includes response.body, "The numbers you keep an eye on."
    assert_select "button[data-modal-id=admin-menu]", text: "Menu"
    assert_select ".fp-button-group-menu__row.fp-button-group--overflow-only"
    assert_select ".fp-button-group__overflow .fp-menu-row[data-modal-id='manage-home-widgets']", text: "Manage widgets"
    assert_select ".fp-button-group-menu__panel .fp-menu-row[data-modal-id='manage-home-widgets']", text: "Manage widgets"
    assert_select ".fp-button-group-menu__row > a", text: "Menu", count: 0
    assert_select "#manage-home-widgets[data-flat-pack--navigable-src-value='/admin/home_widgets']"
    assert_select ".fp-button-group__overflow [data-modal-id='manage-home-widgets'][data-controller='recording-studio-admin--home-widget-modal']"
  end

  test "manage widgets screens list the saved widgets and mark them added in the picker" do
    sign_in_with_role(:edit)
    post "/admin/home_widgets", params: widget_params

    get "/admin/home_widgets", headers: { "Turbo-Frame" => "manage-home-widgets-screen" }

    assert_response :success
    assert_includes response.body, "Add widget"
    assert_includes response.body, "Remove"
    assert_includes response.body, "Compact"
    assert_includes response.body, "data-fp-screen"

    get "/admin/home_widgets/new", headers: { "Turbo-Frame" => "manage-home-widgets-screen" }

    assert_response :success
    assert_includes response.body, "Added"
    assert_includes response.body, "API activity"
    assert_includes response.body, "widget_query"
  end

  test "a view-only person can open the home and the menu but cannot change widgets" do
    sign_in_with_role(:view)

    get "/admin"

    assert_response :success
    assert_select "button[data-modal-id=admin-menu]", text: "Menu"
    assert_select "#admin-menu[data-controller*='flat-pack--navigable']"
    assert_select "#admin-menu .fp-modal-overlay-min.items-start"
    assert_select "turbo-frame#admin-menu-screen[src='/admin/menu']"
    refute_includes response.body, "Manage widgets"
    refute_select "#manage-home-widgets"
    assert_select ".fp-button-group__overflow", count: 0

    get "/admin/menu"

    assert_response :success
    assert_includes response.body, "Find a shortcut, or open a section."

    post "/admin/home_widgets", params: widget_params

    assert_response :forbidden
    assert_equal 0, AdminHomeWidget.count
  end

  test "an editor adds, reorders, and removes a widget and the home frame updates" do
    sign_in_with_role(:edit)

    post "/admin/home_widgets",
         params: widget_params,
         headers: {
           "Turbo-Frame" => "manage-home-widgets-screen",
           "Accept" => "text/vnd.turbo-stream.html, text/html, application/xhtml+xml"
         }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_equal 1, AdminHomeWidget.count
    assert_includes response.body, 'turbo-frame id="admin-home-widgets"'
    assert_includes response.body, "widgets.api_requests.api_activity"
    assert_includes response.body, 'data-fp-screen="true"'

    post "/admin/home_widgets", params: widget_params, as: :turbo_stream

    assert_response :success
    assert_equal 1, AdminHomeWidget.count

    card = post_widget(view_variant: nil)
    compact = AdminHomeWidget.find_by!(view_variant: "compact")
    compact_recording = recording_for(compact)
    card_recording = recording_for(card)
    assert_operator compact_recording.recording_studio_orderable_position,
                    :<,
                    card_recording.recording_studio_orderable_position

    patch "/admin/home_widgets",
          params: { id: card_recording.id, position: 1 },
          as: :turbo_stream

    assert_response :success
    assert_operator card_recording.reload.recording_studio_orderable_position,
                    :<,
                    compact_recording.reload.recording_studio_orderable_position

    get "/admin"

    assert_includes response.body, "widgets.api_requests.api_activity"
    assert_includes response.body, "widget_view_variant=compact"
    assert_includes response.body, "widget_view_variant=__default__"

    delete "/admin/home_widgets/#{compact_recording.id}", as: :turbo_stream

    assert_response :success
    assert compact_recording.reload.trashed_at.present?
    assert_equal 1, RecordingStudio::Recording.kept.where(recordable_type: "AdminHomeWidget").count

    post "/admin/home_widgets", params: widget_params, as: :turbo_stream

    assert_response :success
    assert_nil compact_recording.reload.trashed_at
  end

  test "an unknown widget is rejected and a saved widget outside the menu is left off the home" do
    user = sign_in_with_role(:edit)

    post "/admin/home_widgets", params: widget_params.merge(widget_key: "widgets.missing"), as: :turbo_stream

    assert_response :unprocessable_entity
    assert_equal 0, AdminHomeWidget.count

    recordable = AdminHomeWidget.create!(
      surface_key: "admin",
      widget_key: "widgets.missing",
      section_key: "root",
      source: "section_widget",
      params: {}
    )
    Current.actor = user
    recording = RecordingStudio.record!(
      action: "created",
      recordable: recordable,
      root_recording: admin_root_recording,
      parent_recording: admin_root_recording,
      actor: user
    ).recording
    admin_root_recording.recording_studio_orderable_append!(recording, actor: user)

    get "/admin"

    assert_response :success
    refute_includes response.body, "widgets.missing"
  end

  test "configured defaults render when nothing is saved" do
    sign_in_with_role(:view)
    RecordingStudioAdmin.configuration.default_home_widgets = [
      widget_params.merge(params: { preset_key: "this_week" })
    ]

    get "/admin"

    assert_response :success
    assert_includes response.body, "widgets.api_requests.api_activity"
    refute_includes response.body, "Nothing on the home yet."
    assert_equal 0, AdminHomeWidget.count
  end

  test "the home explains when saved widgets are not ready" do
    sign_in_with_role(:edit)
    original = RecordingStudioAdmin::HomeWidgets::Query.instance_method(:ready?)
    RecordingStudioAdmin::HomeWidgets::Query.define_method(:ready?) { false }

    get "/admin"

    assert_response :success
    assert_includes response.body, "Saved widgets are not set up"
    assert_select "button[data-modal-id=admin-menu]", text: "Menu"
    refute_includes response.body, "Manage widgets"
    assert_select ".fp-button-group__overflow", count: 0
  ensure
    RecordingStudioAdmin::HomeWidgets::Query.define_method(:ready?, original) if original
  end

  test "the menu stays on /admin/menu and /admin/sections" do
    sign_in_with_role(:view)

    get "/admin/menu", headers: { "Turbo-Frame" => "admin-menu-screen" }

    assert_response :success
    assert_select "turbo-frame#admin-menu-screen [data-fp-screen]"
    refute_includes response.body, "flat-pack-page-nav"

    get "/admin/sections"

    assert_response :success
    assert_includes response.body, "Search sections, screens, and links"
  end

  private

  def sign_in_with_role(role)
    user = User.find_or_create_by!(email: "admin-home-widgets-#{role}@example.com") do |record|
      record.password = "Password123!"
      record.password_confirmation = "Password123!"
    end
    grant_admin_access_for_test!(recording: admin_root_recording, actor: user, role: role)
    sign_in user
    user
  end

  def admin_root_recording
    @admin_root_recording ||= begin
      admin_root = AdminRoot.find_or_create_by!(name: "Admin")
      create_root_recording_for_test!(admin_root)
    end
  end

  def widget_params
    {
      widget_key: "widgets.api_requests.api_activity",
      section_key: "root",
      source: "section_widget",
      view_variant: "compact"
    }
  end

  def post_widget(view_variant:)
    post "/admin/home_widgets", params: widget_params.merge(view_variant: view_variant), as: :turbo_stream
    assert_response :success
    AdminHomeWidget.find_by!(view_variant: view_variant)
  end

  def recording_for(recordable)
    RecordingStudio::Recording.find_by!(recordable: recordable)
  end
end
