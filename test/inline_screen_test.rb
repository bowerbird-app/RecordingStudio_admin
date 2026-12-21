# frozen_string_literal: true

require "test_helper"
require "action_controller"
require "action_dispatch/testing/test_response"
require File.expand_path("../app/controllers/recording_studio_admin/screen_request_helpers", __dir__)
require File.expand_path("../app/controllers/recording_studio_admin/inline_screen", __dir__)

class InlineScreenTest < Minitest::Test
  HOST = "http://test.host"

  def test_full_page_resolves_the_screen_and_leaves_rendering_to_the_host
    controller = build_host_controller
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, lambda { |**kwargs|
      @resolve_kwargs = kwargs
      resolved_screen
    }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_nil handled
    assert_same resolved_screen, controller.instance_variable_get(:@screen)
    assert_equal "workspace_stats", @resolve_kwargs.fetch(:key)
    assert_equal false, @resolve_kwargs.fetch(:require_enabled)
    assert_equal true, @resolve_kwargs.fetch(:resolve_widgets)
    assert_equal true, @resolve_kwargs.fetch(:resolve_table)
    assert_equal false, @resolve_kwargs.fetch(:resolve_table_rows)
    assert_nil controller.rendered_partial
  end

  def test_screen_class_resolves_through_its_registered_key
    screen_class = Class.new do
      def self.key
        "workspace_stats"
      end
    end
    controller = build_host_controller

    with_singleton_stub(RecordingStudioAdmin, :resolve_screen, lambda { |**kwargs|
      @resolve_kwargs = kwargs
      Object.new
    }) do
      controller.recording_studio_admin_inline_screen(screen_class)
    end

    assert_equal "workspace_stats", @resolve_kwargs.fetch(:key)
  end

  def test_rejects_an_object_that_is_not_a_screen_class_or_key
    controller = build_host_controller

    error = assert_raises(ArgumentError) do
      controller.recording_studio_admin_inline_screen(Object.new)
    end

    assert_includes error.message, "screen class or registered key"
  end

  def test_turbo_frame_screen_table_renders_the_table_frame_on_the_host_path
    controller = build_host_controller(turbo_frame: "screen-table")
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_equal :frame, handled
    assert_equal "recording_studio_admin/screens/table_frame", controller.rendered_partial
    assert_same resolved_screen, controller.rendered_locals.fetch(:screen)
  end

  def test_turbo_frame_screen_chart_renders_the_chart_frame
    controller = build_host_controller(turbo_frame: "screen-chart")
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_equal :frame, handled
    assert_equal "recording_studio_admin/screens/chart_frame", controller.rendered_partial
    assert_same resolved_screen, controller.rendered_locals.fetch(:screen)
  end

  def test_turbo_frame_screen_filters_renders_the_filters_partial
    controller = build_host_controller(turbo_frame: "screen-filters")
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_equal :frame, handled
    assert_equal "recording_studio_admin/screens/filters", controller.rendered_partial
    assert_same resolved_screen, controller.rendered_locals.fetch(:screen)
  end

  def test_turbo_frame_screen_table_count_renders_the_count_partial
    controller = build_host_controller(turbo_frame: "screen-table-count")
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_equal :frame, handled
    assert_equal "recording_studio_admin/screens/table_count", controller.rendered_partial
    assert_same resolved_screen, controller.rendered_locals.fetch(:screen)
  end

  def test_foreign_turbo_frame_leaves_the_full_host_page
    controller = build_host_controller(turbo_frame: "host-main")
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_nil handled
    assert_same resolved_screen, controller.instance_variable_get(:@screen)
    assert_nil controller.rendered_partial
  end

  def test_turbo_frame_query_param_renders_the_matching_frame
    controller = build_host_controller
    controller.define_singleton_method(:params) { ActionController::Parameters.new(turbo_frame: "screen-chart") }
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_equal :frame, handled
    assert_equal "recording_studio_admin/screens/chart_frame", controller.rendered_partial
  end

  def test_xhr_request_without_a_screen_frame_leaves_the_full_host_page
    controller = build_host_controller(xhr: true)
    resolved_screen = Object.new

    handled = with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { resolved_screen }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end

    assert_nil handled
    assert_same resolved_screen, controller.instance_variable_get(:@screen)
    assert_nil controller.rendered_partial
  end

  def test_region_paths_stay_on_the_host_request_path
    controller = build_host_controller(path: "/library/stats", query_string: "group_by=week")

    chart_path = controller.recording_studio_admin_screen_region_path("workspace_stats", :chart)
    table_path = controller.recording_studio_admin_screen_region_path(
      "workspace_stats",
      :table,
      query: { sort: "created_at", direction: "asc" }
    )
    count_path = controller.recording_studio_admin_screen_region_path("workspace_stats", :table_count)

    assert_equal "/library/stats?group_by=week", chart_path
    assert_equal "/library/stats?direction=asc&sort=created_at", table_path
    assert_equal "/library/stats?group_by=week", count_path
    refute_includes chart_path, "/admin/screens"
    refute_includes table_path, "/chart"
    refute_includes table_path, "/table"
  end

  def test_mounted_admin_region_paths_keep_chart_and_table_suffixes
    controller = MountedAdminController.new
    controller.set_request! ActionDispatch::TestRequest.create("PATH_INFO" => "/admin/screens/workspace_stats")

    path = controller.recording_studio_admin_screen_region_path("workspace_stats", :chart, query: {})

    assert_equal "/admin/screens/workspace_stats/chart", path
  end

  def test_helper_renders_the_screen_body_partial
    helper = Object.new
    helper.extend(RecordingStudioAdmin::InlineScreenHelper)
    helper.define_singleton_method(:render) do |partial:, locals:|
      @rendered = [partial, locals]
    end
    screen = Object.new

    helper.render_recording_studio_admin_screen(screen)

    assert_equal ["recording_studio_admin/screens/body", { screen: screen }], helper.instance_variable_get(:@rendered)
  end

  def test_inline_context_uses_the_host_access_recording_not_the_admin_root_resolver
    recording = Object.new
    actor = Object.new
    controller = build_host_controller
    original_resolver = RecordingStudioAdmin.configuration.access_recording_resolver
    RecordingStudioAdmin.configuration.access_recording_resolver = ->(_context) { Object.new }

    with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { Object.new }) do
      controller.recording_studio_admin_inline_screen("workspace_stats", actor: actor, access_recording: recording)
    end
    context = controller.recording_studio_admin_context

    assert_same actor, context.current_actor
    assert_same recording, context.access_recording
    assert_equal "/library/stats", context.admin_screen_path("workspace_stats")
    assert_nil context.admin_screen_path("item_types")
  ensure
    RecordingStudioAdmin.configuration.access_recording_resolver = original_resolver
  end

  def test_inline_admin_screen_path_keeps_host_query_and_ignores_engine_screen_path
    controller = build_host_controller(path: "/library/stats", query_string: "group_by=week")
    controller.define_singleton_method(:screen_path) { |key| "/admin/screens/#{key}" }

    with_singleton_stub(RecordingStudioAdmin, :resolve_screen, ->(**) { Object.new }) do
      controller.recording_studio_admin_inline_screen("workspace_stats")
    end
    context = controller.recording_studio_admin_context

    assert_equal "/library/stats", context.admin_screen_path("workspace_stats")
    assert_nil context.admin_screen_path("users")
  end

  private

  def build_host_controller(turbo_frame: nil, xhr: false, path: "/library/stats", query_string: "")
    env = {
      "PATH_INFO" => path,
      "QUERY_STRING" => query_string
    }
    env["HTTP_TURBO_FRAME"] = turbo_frame if turbo_frame
    env["HTTP_X_REQUESTED_WITH"] = "XMLHttpRequest" if xhr

    HostController.new.tap do |controller|
      request = ActionDispatch::TestRequest.create(env)
      request.path_info = path
      controller.set_request! request
      controller.set_response! ActionDispatch::TestResponse.new
      controller.response.request = controller.request
      controller.define_singleton_method(:params) do
      @inline_screen_test_params ||= ActionController::Parameters.new({})
    end
      controller.singleton_class.attr_reader :rendered_partial, :rendered_locals
      controller.define_singleton_method(:render) do |partial:, locals:|
        @rendered_partial = partial
        @rendered_locals = locals
      end
    end
  end

  class HostController < ActionController::Base
    include RecordingStudioAdmin::InlineScreen
  end

  class MountedAdminController < ActionController::Base
    include RecordingStudioAdmin::ScreenRequestHelpers

    def recording_studio_admin_context
      AdminRegionContextStub.new
    end
  end

  class AdminRegionContextStub
    def admin_screen_path(key)
      "/admin/screens/#{key}"
    end
  end
end
