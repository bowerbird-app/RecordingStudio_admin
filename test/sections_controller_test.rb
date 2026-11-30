# frozen_string_literal: true

require "test_helper"
require "action_controller"
require "action_dispatch/testing/test_response"
require File.join(
  Gem.loaded_specs.fetch("recording_studio").full_gem_path,
  "app/helpers/recording_studio/layout_helper"
)
require File.expand_path("../app/controllers/recording_studio_admin/application_controller", __dir__)
require File.expand_path("../app/controllers/recording_studio_admin/sections_controller", __dir__)
require File.expand_path("../app/controllers/recording_studio_admin/section_widgets_controller", __dir__)
require File.expand_path("../app/controllers/recording_studio_admin/screen_widgets_controller", __dir__)

class SectionsControllerTest < Minitest::Test
  def test_show_passes_a_missing_key_through
    controller = build_controller(params: ActionController::Parameters.new)
    expected_context = Object.new
    resolved_section = Object.new
    resolved_key = :unset

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_section, lambda { |key:, context:, resolve_widgets:|
      resolved_key = key
      assert_nil key
      assert_same expected_context, context
      assert_equal false, resolve_widgets
      resolved_section
    }) do
      controller.show
    end

    assert_nil resolved_key
    assert_same resolved_section, controller.instance_variable_get(:@section)
  end

  def test_show_uses_explicit_section_key_when_present
    controller = build_controller(params: ActionController::Parameters.new(key: "users"))
    expected_context = Object.new
    resolved_key = nil

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_section, lambda { |key:, context:, resolve_widgets:|
      resolved_key = key
      assert_same expected_context, context
      assert_equal false, resolve_widgets
      Object.new
    }) do
      controller.show
    end

    assert_equal "users", resolved_key
  end

  def test_show_resolves_widget_values_when_async_widgets_are_disabled
    controller = build_controller(params: ActionController::Parameters.new(key: "users"))
    expected_context = Object.new
    original_enabled = RecordingStudioAdmin.configuration.async_widgets.enabled

    RecordingStudioAdmin.configuration.async_widgets.enabled = false
    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }

    with_singleton_stub(RecordingStudioAdmin, :resolve_section, lambda { |key:, context:, resolve_widgets:|
      assert_equal "users", key
      assert_same expected_context, context
      assert_equal true, resolve_widgets
      Object.new
    }) do
      controller.show
    end
  ensure
    RecordingStudioAdmin.configuration.async_widgets.enabled = original_enabled
  end

  def test_section_widget_endpoint_resolves_widget_through_parent_section
    controller = build_controller(
      params: ActionController::Parameters.new(section_key: "users", widget_key: "widgets.users.total")
    )
    expected_context = Object.new
    resolved_widget = Object.new

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }
    controller.define_singleton_method(:render) do |partial:, locals:|
      @rendered_partial = partial
      @rendered_locals = locals
    end

    with_singleton_stub(RecordingStudioAdmin::Resolvers::SectionResolver, :resolve_widget,
                        lambda { |key:, widget_key:, view_variant:, usage_index:, context:|
                          assert_equal "users", key
                          assert_equal "widgets.users.total", widget_key
                          assert_nil view_variant
                          assert_nil usage_index
                          assert_same expected_context, context
                          resolved_widget
                        }) do
      controller.show
    end

    assert_equal "recording_studio_admin/shared/widget_frame", controller.instance_variable_get(:@rendered_partial)
    assert_equal({ parent: :section, parent_key: "users", widget: resolved_widget },
                 controller.instance_variable_get(:@rendered_locals))
  end

  def test_screen_widget_endpoint_resolves_widget_through_parent_screen
    controller = build_controller(
      params: ActionController::Parameters.new(
        screen_key: "users",
        widget_key: "widgets.users.total",
        widget_usage_index: "0"
      )
    )
    expected_context = Object.new
    resolved_widget = Object.new

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }
    controller.define_singleton_method(:render) do |partial:, locals:|
      @rendered_partial = partial
      @rendered_locals = locals
    end

    with_singleton_stub(RecordingStudioAdmin::Resolvers::ScreenResolver, :resolve_widget,
                        lambda { |key:, widget_key:, view_variant:, usage_index:, context:|
                          assert_equal "users", key
                          assert_equal "widgets.users.total", widget_key
                          assert_nil view_variant
                          assert_equal "0", usage_index
                          assert_same expected_context, context
                          resolved_widget
                        }) do
      controller.show
    end

    assert_equal "recording_studio_admin/shared/widget_frame", controller.instance_variable_get(:@rendered_partial)
    assert_equal({ parent: :screen, parent_key: "users", widget: resolved_widget },
                 controller.instance_variable_get(:@rendered_locals))
  end

  def test_screen_widget_endpoint_applies_render_variant_after_usage_resolution
    controller = build_controller(
      params: ActionController::Parameters.new(
        screen_key: "users",
        widget_key: "widgets.users.total",
        widget_view_variant: "__default__",
        widget_usage_index: "0",
        widget_render_variant: "compact"
      )
    )
    expected_context = Object.new
    resolved_widget = Struct.new(:view_variant, keyword_init: true) do
      def with(**attributes)
        self.class.new(view_variant: attributes.fetch(:view_variant, view_variant))
      end
    end.new

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }
    controller.define_singleton_method(:render) do |partial:, locals:|
      @rendered_partial = partial
      @rendered_locals = locals
    end

    with_singleton_stub(RecordingStudioAdmin::Resolvers::ScreenResolver, :resolve_widget,
                        lambda { |key:, widget_key:, view_variant:, usage_index:, context:|
                          assert_equal "users", key
                          assert_equal "widgets.users.total", widget_key
                          assert_equal "__default__", view_variant
                          assert_equal "0", usage_index
                          assert_same expected_context, context
                          resolved_widget
                        }) do
      controller.show
    end

    widget = controller.instance_variable_get(:@rendered_locals).fetch(:widget)
    assert_equal :compact, widget.view_variant
  end

  def test_screen_widget_endpoint_applies_a_card_render_variant
    controller = build_controller(
      params: ActionController::Parameters.new(
        screen_key: "users",
        widget_key: "widgets.users.total",
        widget_view_variant: "__default__",
        widget_render_variant: "card"
      )
    )
    expected_context = Object.new
    resolved_widget = Struct.new(:view_variant, keyword_init: true) do
      def with(**attributes)
        self.class.new(view_variant: attributes.fetch(:view_variant, view_variant))
      end
    end.new

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }
    controller.define_singleton_method(:render) do |partial:, locals:|
      @rendered_partial = partial
      @rendered_locals = locals
    end

    with_singleton_stub(RecordingStudioAdmin::Resolvers::ScreenResolver, :resolve_widget,
                        lambda { |key:, widget_key:, view_variant:, usage_index:, context:|
                          assert_equal "users", key
                          assert_equal "widgets.users.total", widget_key
                          assert_equal "__default__", view_variant
                          assert_nil usage_index
                          assert_same expected_context, context
                          resolved_widget
                        }) do
      controller.show
    end

    widget = controller.instance_variable_get(:@rendered_locals).fetch(:widget)
    assert_equal :card, widget.view_variant
  end

  def test_screen_widget_endpoint_falls_back_to_compact_for_an_unknown_render_variant
    controller = build_controller(
      params: ActionController::Parameters.new(
        screen_key: "users",
        widget_key: "widgets.users.total",
        widget_view_variant: "card",
        widget_render_variant: "tiny"
      )
    )
    expected_context = Object.new
    resolved_widget = Struct.new(:view_variant, keyword_init: true) do
      def with(**attributes)
        self.class.new(view_variant: attributes.fetch(:view_variant, view_variant))
      end
    end.new

    controller.define_singleton_method(:recording_studio_admin_context) { expected_context }
    controller.define_singleton_method(:render) do |partial:, locals:|
      @rendered_partial = partial
      @rendered_locals = locals
    end

    with_singleton_stub(RecordingStudioAdmin::Resolvers::ScreenResolver, :resolve_widget,
                        lambda { |key:, widget_key:, view_variant:, usage_index:, context:|
                          assert_equal "users", key
                          assert_equal "widgets.users.total", widget_key
                          assert_equal "card", view_variant
                          assert_nil usage_index
                          assert_same expected_context, context
                          resolved_widget
                        }) do
      controller.show
    end

    widget = controller.instance_variable_get(:@rendered_locals).fetch(:widget)
    assert_equal :compact, widget.view_variant
  end

  def test_screen_render_variant_accepts_card_and_compact_and_falls_back
    assert_equal :card, RecordingStudioAdmin::Section.screen_render_variant("CARD")
    assert_equal :compact, RecordingStudioAdmin::Section.screen_render_variant(:compact)
    assert_equal :compact, RecordingStudioAdmin::Section.screen_render_variant(nil)
    assert_equal :compact, RecordingStudioAdmin::Section.screen_render_variant("tiny")
  end

  private

  def build_controller(params:)
    controller_class = if params.key?(:section_key)
                         RecordingStudioAdmin::SectionWidgetsController
                       elsif params.key?(:screen_key)
                         RecordingStudioAdmin::ScreenWidgetsController
                       else
                         RecordingStudioAdmin::SectionsController
                       end

    controller_class.new.tap do |controller|
      controller.set_request! ActionDispatch::TestRequest.create
      controller.set_response! ActionDispatch::TestResponse.new
      controller.define_singleton_method(:params) { params }
    end
  end
end
