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
    assert_empty controller.instance_variable_get(:@link_groups)
    assert_equal(["In Users"], controller.instance_variable_get(:@search_result_groups).map do |group|
      group.fetch(:title)
    end)
  end

  def test_show_groups_search_results_with_a_links_group
    controller = build_controller(params: ActionController::Parameters.new(q: "api"))
    sections = [ResolvedSection.new(key: "api", title: "API", subtitle: nil, icon: nil,
                                    url: "/admin/sections/api")]
    items = [
      ResolvedItem.new(type: :section, key: "api", title: "API", subtitle: "Traffic", icon: nil,
                       url: "/admin/sections/api", search_text: "section api traffic"),
      ResolvedItem.new(type: :link, key: "status", title: "API status", subtitle: "Uptime", icon: nil,
                       url: "/status", search_text: "api status uptime outside", group: "Outside"),
      ResolvedItem.new(type: :screen, key: "api_requests", title: "API requests", subtitle: "Traffic", icon: nil,
                       url: "/admin/screens/api_requests", search_text: "screen api requests traffic"),
      ResolvedItem.new(type: :screen, key: "user_sign_ins", title: "User sign-ins", subtitle: "Access", icon: nil,
                       url: "/admin/screens/user_sign_ins",
                       search_text: "screen user sign-ins access",
                       parent_key: "users")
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

    titles = controller.instance_variable_get(:@search_result_groups).map { |group| group.fetch(:title) }

    assert_equal %w[Sections Links Screens], titles
    assert_equal ["status"], controller.instance_variable_get(:@search_result_groups)[1].fetch(:items).map(&:key)
    assert_equal "Sections",
                 I18n.t("recording_studio.admin.home.search_groups.sections", default: "Sections")
    assert_equal "Links",
                 I18n.t("recording_studio.admin.home.search_groups.links", default: "Links")
    assert_equal "Screens",
                 I18n.t("recording_studio.admin.home.search_groups.screens", default: "Screens")
  end

  def test_show_groups_registered_links_when_there_is_no_query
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

    groups = controller.instance_variable_get(:@link_groups)
    titles = groups.map { |group| group.fetch(:title) }
    assert_equal %w[Links Outside], titles
    assert_equal ["docs"], groups.first.fetch(:items).map(&:key)
    assert_equal ["status"], groups.last.fetch(:items).map(&:key)
    assert_empty controller.instance_variable_get(:@matching_admin_items)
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
