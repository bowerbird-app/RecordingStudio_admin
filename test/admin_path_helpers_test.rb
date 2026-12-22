# frozen_string_literal: true

require "test_helper"

class AdminPathHelpersTest < Minitest::Test
  class AiCallsScreen < RecordingStudioAdmin::Screen
    key "ai_calls"
  end

  class WebhooksSection < RecordingStudioAdmin::Section
    key "webhooks"
  end

  def setup
    @original_registry = RecordingStudioAdmin.instance_variable_get(:@registry)
    @original_surfaces = RecordingStudioAdmin.configuration.surfaces.dup
    @original_default_mount_path = RecordingStudioAdmin.configuration.default_mount_path
    RecordingStudioAdmin.instance_variable_set(:@registry, RecordingStudioAdmin::Registry.new)
    RecordingStudioAdmin.configuration.surfaces.clear
    RecordingStudioAdmin.configuration.default_mount_path = "/admin"
    RecordingStudioAdmin.register_screen(AiCallsScreen)
    RecordingStudioAdmin.register_section(WebhooksSection)
    RecordingStudioAdmin.configuration.surface(:admin, path: "/admin")
  end

  def teardown
    RecordingStudioAdmin.instance_variable_set(:@registry, @original_registry)
    RecordingStudioAdmin.configuration.surfaces.clear
    @original_surfaces.each { |key, surface| RecordingStudioAdmin.configuration.surfaces[key] = surface }
    RecordingStudioAdmin.configuration.default_mount_path = @original_default_mount_path
  end

  def test_screen_path_for_registered_symbol_and_string_keys
    assert_equal "/admin/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls)
    assert_equal "/admin/screens/ai_calls", RecordingStudioAdmin.screen_path("ai_calls")
  end

  def test_section_path_for_registered_symbol_and_string_keys
    assert_equal "/admin/sections/webhooks", RecordingStudioAdmin.section_path(:webhooks)
    assert_equal "/admin/sections/webhooks", RecordingStudioAdmin.section_path("webhooks")
  end

  def test_screen_path_appends_query_and_omits_nil_values
    assert_equal "/admin/screens/ai_calls?run_status=failed",
                 RecordingStudioAdmin.screen_path(:ai_calls, run_status: "failed")
    assert_equal "/admin/screens/ai_calls?queue=mailers&run_status=failed",
                 RecordingStudioAdmin.screen_path("ai_calls", run_status: "failed", queue: "mailers", actor: nil)
    assert_equal "/admin/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls, run_status: nil)
  end

  def test_section_path_appends_query_and_omits_nil_values
    assert_equal "/admin/sections/webhooks?status=open",
                 RecordingStudioAdmin.section_path(:webhooks, status: "open")
    assert_equal "/admin/sections/webhooks?owner=ops&status=open",
                 RecordingStudioAdmin.section_path("webhooks", status: "open", owner: "ops", actor: nil)
    assert_equal "/admin/sections/webhooks", RecordingStudioAdmin.section_path(:webhooks, status: nil)
  end

  def test_custom_mount_path
    RecordingStudioAdmin.configuration.surfaces.clear
    RecordingStudioAdmin.configuration.default_mount_path = "/staff"
    RecordingStudioAdmin.configuration.surface(:staff, path: "/staff/")

    assert_equal "/staff/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls)
    assert_equal "/staff/sections/webhooks", RecordingStudioAdmin.section_path(:webhooks)
  end

  def test_root_mount_path_does_not_double_slash
    RecordingStudioAdmin.configuration.surfaces.clear
    RecordingStudioAdmin.configuration.default_mount_path = "/"
    RecordingStudioAdmin.configuration.surface(:root, path: "/")

    assert_equal "/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls)
    assert_equal "/sections/webhooks", RecordingStudioAdmin.section_path(:webhooks)
  end

  def test_explicit_surface_selection
    RecordingStudioAdmin.configuration.surface(:stats, path: "/stats")

    assert_equal "/stats/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls, surface: :stats)
    assert_equal "/stats/sections/webhooks", RecordingStudioAdmin.section_path("webhooks", surface: "stats")
    assert_nil RecordingStudioAdmin.screen_path(:ai_calls, surface: :missing)
    assert_nil RecordingStudioAdmin.section_path(:webhooks, surface: :missing)
  end

  def test_multiple_surfaces_prefer_default_mount_path
    RecordingStudioAdmin.configuration.surface(:stats, path: "/stats")

    assert_equal "/admin/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls)
    assert_equal "/admin/sections/webhooks", RecordingStudioAdmin.section_path(:webhooks)
  end

  def test_multiple_surfaces_without_default_mount_match_return_nil
    RecordingStudioAdmin.configuration.surfaces.clear
    RecordingStudioAdmin.configuration.default_mount_path = "/admin"
    RecordingStudioAdmin.configuration.surface(:staff, path: "/staff")
    RecordingStudioAdmin.configuration.surface(:stats, path: "/stats")

    assert_nil RecordingStudioAdmin.screen_path(:ai_calls)
    assert_nil RecordingStudioAdmin.section_path(:webhooks)
  end

  def test_single_surface_is_used_when_default_mount_path_does_not_match
    RecordingStudioAdmin.configuration.surfaces.clear
    RecordingStudioAdmin.configuration.default_mount_path = "/admin"
    RecordingStudioAdmin.configuration.surface(:staff, path: "/staff")

    assert_equal "/staff/screens/ai_calls", RecordingStudioAdmin.screen_path(:ai_calls)
    assert_equal "/staff/sections/webhooks", RecordingStudioAdmin.section_path(:webhooks)
  end

  def test_no_surfaces_registered_returns_nil
    RecordingStudioAdmin.configuration.surfaces.clear

    assert_nil RecordingStudioAdmin.screen_path(:ai_calls)
    assert_nil RecordingStudioAdmin.section_path(:webhooks)
  end

  def test_unregistered_or_blank_keys_return_nil
    assert_nil RecordingStudioAdmin.screen_path(:missing)
    assert_nil RecordingStudioAdmin.section_path("missing")
    assert_nil RecordingStudioAdmin.screen_path(nil)
    assert_nil RecordingStudioAdmin.section_path("")
    assert_nil RecordingStudioAdmin.screen_path("  ")
    assert_nil RecordingStudioAdmin.section_path("  ")
  end
end
