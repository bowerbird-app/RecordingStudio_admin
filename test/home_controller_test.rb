# frozen_string_literal: true

require "test_helper"
require "action_controller"
require "action_dispatch/testing/test_response"
require File.join(
  Gem.loaded_specs.fetch("recording_studio").full_gem_path,
  "app/helpers/recording_studio/layout_helper"
)
require File.expand_path("../app/controllers/recording_studio_admin/application_controller", __dir__)
require File.expand_path("../app/controllers/recording_studio_admin/home_controller", __dir__)

class HomeControllerTest < Minitest::Test
  ResolvedSection = Struct.new(:key, :title, :subtitle, :icon, :url, keyword_init: true)
  ResolvedItem = Struct.new(:type, :key, :title, :subtitle, :icon, :url, :search_text, :parent_key, :group,
                            keyword_init: true)

  def test_show_assigns_sections_links_and_filters_admin_items_by_search_query
    controller = build_controller(params: ActionController::Parameters.new(q: "user", type: "screens"))
    sections = [ResolvedSection.new(key: "users", title: "Users", subtitle: nil, icon: nil,
                                    url: "/admin/sections/users")]
    items = [
      ResolvedItem.new(type: :section, key: "users", title: "Users", subtitle: "People", icon: nil,
                       url: "/admin/sections/users", search_text: "section users people"),
      ResolvedItem.new(type: :screen, key: "user_sign_ins", title: "User sign-ins", subtitle: "Access", icon: nil,
                       url: "/admin/screens/user_sign_ins",
                       search_text: "screen user sign-ins access",
                       parent_key: "users"),
      ResolvedItem.new(type: :link, key: "docs", title: "Docs", subtitle: "Read the guide", icon: :book_open,
                       url: "/docs", search_text: "docs read the guide help", group: "Help"),
      ResolvedItem.new(type: :screen, key: "api_requests", title: "API requests", subtitle: "Traffic", icon: nil,
                       url: "/admin/screens/api_requests", search_text: "screen api requests traffic")
    ]
    expected_context = Object.new

    expected_context.define_singleton_method(:available_admin_items) do |include:|
      raise "unexpected include" unless include == %i[sections screens links]

      items
    end

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_sections, lambda { |context:|
      assert_same expected_context, context
      sections
    }) do
      controller.show
    end

    assert_same sections, controller.instance_variable_get(:@sections)
    assert_equal "user", controller.instance_variable_get(:@search_query)
    assert_equal "screens", controller.instance_variable_get(:@search_type)
    assert_same items, controller.instance_variable_get(:@admin_items)
    assert_equal %w[user_sign_ins], controller.instance_variable_get(:@matching_admin_items).map(&:key)
    assert_empty controller.instance_variable_get(:@browse_links)
    screen = controller.instance_variable_get(:@matching_admin_items).first
    assert_equal "Users", controller.home_row_subtitle(screen)

    search = controller.instance_variable_get(:@home_search)
    visible = search.rows.reject(&:hidden)
    visible_keys = visible.map { |row| row.data.fetch(:key) }
    assert_equal ["user_sign_ins"], visible_keys
    assert_equal "Users", visible.first.subtitle
    assert_equal "screen user sign-ins access", visible.first.data.fetch(:search_text)
    hidden = search.rows.select(&:hidden)
    assert_includes hidden.map { |row| row.data.fetch(:key) }, "docs"
    assert_includes hidden.map { |row| row.data.fetch(:key) }, "api_requests"
    assert hidden.select { |row| row.data[:browse_section] == "true" }.all?(&:hidden)
    assert_equal 1, search.visible_count
    assert search.empty_search_hidden?
    refute search.list_hidden?
  end

  def test_show_ranks_matches_by_title_before_description
    controller = build_controller(params: ActionController::Parameters.new(q: "install"))
    items = [
      ResolvedItem.new(type: :link, key: "notes", title: "Notes", subtitle: "How to install", icon: nil,
                       url: "/notes", search_text: "notes how to install", group: "Guides"),
      ResolvedItem.new(type: :section, key: "reinstall", title: "Reinstall", subtitle: "Again", icon: nil,
                       url: "/admin/sections/reinstall", search_text: "reinstall again"),
      ResolvedItem.new(type: :link, key: "guide", title: "Install guide", subtitle: "Mounting", icon: nil,
                       url: "/docs/install", search_text: "install guide mounting"),
      ResolvedItem.new(type: :link, key: "exact", title: "Install", subtitle: "Shortcut", icon: nil,
                       url: "/install", search_text: "install shortcut"),
      ResolvedItem.new(type: :section, key: "jobs", title: "Jobs", subtitle: "Queues", icon: nil,
                       url: "/admin/sections/jobs", search_text: "jobs queues")
    ]
    expected_context = Object.new
    expected_context.define_singleton_method(:available_admin_items) { |include:| items if include }
    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_sections, ->(**) { [] }) do
      controller.show
    end

    assert_equal %w[exact guide reinstall notes],
                 controller.instance_variable_get(:@matching_admin_items).map(&:key)
    assert_empty controller.instance_variable_get(:@browse_links)
  end

  def test_show_lists_links_before_sections_when_there_is_no_query
    controller = build_controller(params: ActionController::Parameters.new)
    items = [
      ResolvedItem.new(type: :link, key: "docs", title: "Docs", subtitle: "Read the guide", icon: :book_open,
                       url: "/docs", search_text: "docs read the guide", group: nil),
      ResolvedItem.new(type: :link, key: "status", title: "Status", subtitle: "Uptime", icon: :signal,
                       url: "/status", search_text: "status uptime outside", group: "Outside"),
      ResolvedItem.new(type: :section, key: "root", title: "Admin", subtitle: nil, icon: nil,
                       url: "/admin/sections/root", search_text: "section root admin")
    ]
    expected_context = Object.new
    expected_context.define_singleton_method(:available_admin_items) do |include:|
      raise "unexpected include" unless include == %i[sections screens links]

      items
    end
    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_sections, ->(**) { [] }) do
      controller.show
    end

    links = controller.instance_variable_get(:@browse_links)
    assert_equal %w[docs status], links.map(&:key)
    assert_equal "Outside", links.last.group
    assert_empty controller.instance_variable_get(:@matching_admin_items)

    visible = controller.instance_variable_get(:@home_search).rows.reject(&:hidden)
    visible_keys = visible.map { |row| row.data.fetch(:key) }
    assert_equal %w[docs status], visible_keys
    assert(visible.all? { |row| row.data.fetch(:type) == "link" })
  end

  def test_frame_detection_keeps_the_full_page_unless_flatpack_accepts_a_screen_frame
    controller = build_controller(params: ActionController::Parameters.new)
    controller.define_singleton_method(:requested_turbo_frame_id) { "admin-home" }

    assert_nil controller.admin_home_navigable_modal_id
    assert_equal "admin-home", controller.admin_home_search_frame

    controller.define_singleton_method(:requested_turbo_frame_id) { "  " }
    assert_nil controller.admin_home_navigable_modal_id

    controller.define_singleton_method(:requested_turbo_frame_id) { "admin-menu-screen" }
    if defined?(FlatPack::Modal::Component)
      assert_equal "admin-menu", controller.admin_home_navigable_modal_id
      assert_equal FlatPack::Modal::Component.screen_frame_id("admin-menu"), controller.admin_home_search_frame
    else
      assert_nil controller.admin_home_navigable_modal_id
      assert_equal "admin-home", controller.admin_home_search_frame
    end

    controller.define_singleton_method(:requested_turbo_frame_id) { "9menu-screen" }
    assert_nil controller.admin_home_navigable_modal_id

    controller.define_singleton_method(:requested_turbo_frame_id) { "sidebar" }
    assert_nil controller.admin_home_navigable_modal_id
    assert_equal "admin-home", controller.admin_home_search_frame
  end

  def test_show_type_filter_can_keep_only_links
    controller = build_controller(params: ActionController::Parameters.new(q: "guide", type: "links"))
    items = [
      ResolvedItem.new(type: :section, key: "guide", title: "Guide", subtitle: nil, icon: nil,
                       url: "/admin/sections/guide", search_text: "guide"),
      ResolvedItem.new(type: :link, key: "docs", title: "Docs", subtitle: "Guide", icon: nil,
                       url: "/docs", search_text: "docs guide", group: nil)
    ]
    expected_context = Object.new
    expected_context.define_singleton_method(:available_admin_items) { |include:| items if include }
    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_sections, ->(**) { [] }) do
      controller.show
    end

    assert_equal "links", controller.instance_variable_get(:@search_type)
    assert_equal ["docs"], controller.instance_variable_get(:@matching_admin_items).map(&:key)
  end

  private

  def build_controller(params:)
    RecordingStudioAdmin::HomeController.new.tap do |controller|
      controller.set_request! ActionDispatch::TestRequest.create
      controller.set_response! ActionDispatch::TestResponse.new
      controller.define_singleton_method(:params) { params }
    end
  end
end
