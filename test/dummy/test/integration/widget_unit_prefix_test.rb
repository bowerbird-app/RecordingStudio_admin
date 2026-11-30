# frozen_string_literal: true

require "test_helper"

class WidgetUnitPrefixTest < ActionDispatch::IntegrationTest
  test "compact metric shows the prefix, the exact tooltip, and the unit label" do
    html = render_metric_widget(
      value: 3432.5,
      metadata: { unit_prefix: "$", unit_label: "/day" }
    )

    assert_includes html, '<span class="whitespace-nowrap text-3xl font-bold tabular-nums">$3.4K</span>'
    assert_includes html, "$3,432.5"
    assert_includes html, '<span class="text-xs text-(--surface-muted-content-color)">/day</span>'
    refute_includes html, "$-"
  end

  test "compact metric puts a negative sign before the prefix" do
    html = render_metric_widget(value: -3432.5, metadata: { unit_prefix: "$" })

    assert_includes html, "-$3.4K"
    assert_includes html, "-$3,432.5"
    refute_includes html, "$-"
  end

  test "compact metric prefixes a number that is not compacted" do
    html = render_metric_widget(value: 12, metadata: { "unit_prefix" => "$" })

    assert_includes html, '<span class="whitespace-nowrap text-3xl font-bold tabular-nums">$12</span>'
    refute_includes html, "$12,"
    refute_includes html, "flat-pack--tooltip"
  end

  test "string metric values ignore the prefix" do
    html = render_metric_widget(value: "pending", metadata: { unit_prefix: "$", unit_label: "/day" })

    assert_includes html, '<span class="whitespace-nowrap text-3xl font-bold tabular-nums">pending</span>'
    assert_includes html, '<span class="text-xs text-(--surface-muted-content-color)">/day</span>'
    refute_includes html, "$"
  end

  test "compact metric without a prefix matches the previous display" do
    html = render_metric_widget(value: 23_635.64, metadata: { unit_label: "requests" })

    assert_includes html, '<span class="whitespace-nowrap text-3xl font-bold tabular-nums">23.6K</span>'
    assert_includes html, "23,635.64"
    assert_includes html, '<span class="text-xs text-(--surface-muted-content-color)">requests</span>'
    refute_includes html, "$"
  end

  test "full card shows the prefix and the unit label beside the value" do
    html = render_metric_widget(
      value: 3432.5,
      view_variant: nil,
      metadata: { unit_prefix: "$", unit_label: "/day" }
    )
    value = metric_node(html, "text-5xl font-bold")

    assert_equal "$3432.5", value.text
    assert_equal "/day", unit_text(html)
    refute_includes html, "$3.4K"
    refute_includes html, "$-"
  end

  test "full card puts a negative sign before the prefix" do
    html = render_metric_widget(value: -3432.5, view_variant: nil, metadata: { unit_prefix: "$" })

    assert_equal "-$3432.5", metric_node(html, "text-5xl font-bold").text
    refute_includes html, "$-"
  end

  test "full card string values ignore the prefix" do
    html = render_metric_widget(
      value: "pending",
      view_variant: nil,
      metadata: { unit_prefix: "$", unit_label: "/day" }
    )

    assert_equal "pending", metric_node(html, "text-5xl font-bold").text
    assert_equal "/day", unit_text(html)
    refute_includes html, "$"
  end

  test "full card without a prefix keeps the plain value" do
    html = render_metric_widget(value: 23_635.64, view_variant: nil, metadata: {})

    assert_equal 23_635.64.to_s, metric_node(html, "text-5xl font-bold").text
    assert_nil unit_text(html)
    refute_includes html, "$"
    refute_includes html, "23.6K"
  end

  test "full card without a prefix still shows the unit label as muted text" do
    html = render_metric_widget(value: 42, view_variant: nil, metadata: { unit_label: "requests" })

    assert_includes html, '<span class="text-5xl font-bold">42</span>'
    assert_equal "requests", unit_text(html)
    refute_includes html, "$"
    refute_includes html, "flat-pack--tooltip"
  end

  private

  def render_metric_widget(value:, metadata:, view_variant: :compact)
    widget = RecordingStudioAdmin::Results::ResolvedWidget.new(
      key: "widgets.test.unit_prefix",
      type: :number,
      title: "Revenue",
      subtitle: nil,
      description: nil,
      info: nil,
      value: value,
      change: nil,
      change_good_when: :up,
      link_to: nil,
      link_label: nil,
      series: nil,
      chart_type: nil,
      chart_options: {},
      list_options: {},
      items: nil,
      rows: nil,
      metadata: metadata,
      view_variant: view_variant,
      show_metric: true,
      show_change: false,
      show_period: false
    )
    RecordingStudioAdmin::ApplicationController.renderer.render(
      partial: "recording_studio_admin/shared/widget",
      locals: {
        widget: widget,
        presenter: RecordingStudioAdmin::Widgets::Presenter.new(widget)
      }
    )
  end

  def metric_node(html, class_name)
    Nokogiri::HTML5.fragment(html).at_css("span.#{class_name.split.join('.')}")
  end

  def unit_text(html)
    node = Nokogiri::HTML5.fragment(html).at_css("span.fp-text")
    return if node.nil?

    assert_includes node["class"], "fp-type-body--sm"
    assert_includes node["class"], "text-[var(--surface-muted-content-color)]"
    node.text.strip
  end
end
