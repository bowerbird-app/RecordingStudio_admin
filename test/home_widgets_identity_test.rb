# frozen_string_literal: true

require "test_helper"

class HomeWidgetsIdentityTest < Minitest::Test
  def test_the_same_widget_key_with_different_params_is_a_different_usage
    compact = {
      widget_key: "widgets.api_requests.api_activity",
      section_key: "root",
      source: :section_widget,
      view_variant: :compact,
      params: { preset_key: :this_week }
    }
    card = compact.merge(view_variant: nil, params: { "preset_key" => "this_month" })

    assert RecordingStudioAdmin::HomeWidgetsIdentity.same?(compact, compact.merge(source: "section_widget"))
    refute RecordingStudioAdmin::HomeWidgetsIdentity.same?(compact, card)
  end

  def test_a_blank_variant_matches_the_default_variant
    saved = { widget_key: "widgets.jobs", section_key: "jobs", source: "section_widget", view_variant: "", params: {} }
    available = { key: "widgets.jobs", section_key: "jobs", source: :section_widget, view_variant: nil, params: {} }

    assert RecordingStudioAdmin::HomeWidgetsIdentity.same?(saved, available)
  end
end
