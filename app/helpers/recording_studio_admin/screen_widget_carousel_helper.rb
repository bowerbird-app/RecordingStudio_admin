# frozen_string_literal: true

module RecordingStudioAdmin
  module ScreenWidgetCarouselHelper
    def recording_studio_screen_widget_carousel(widgets)
      count = widgets.size
      FlatPack::Carousel::Component.new(
        side_preview: count > 1, bleed: true,
        items_per_view_mobile: 1, items_per_view_tablet: 2, items_per_view_desktop: 3,
        show_indicators: false, show_counter: false, show_captions: false, show_controls: count > 3,
        aria_label: t("recording_studio.admin.widgets.carousel_label"),
        class: "mb-6", style: "--carousel-bleed: var(--layout-content-inset)"
      )
    end
  end
end
