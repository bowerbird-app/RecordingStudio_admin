# frozen_string_literal: true

require "test_helper"

class UpgradeNotesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_docs_cover_the_2_34_1_activity_log_actor_names
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    screen = File.read(File.join(ROOT, "lib/recording_studio_admin/admin_activity_logs_screen.rb"))
    notes = upgrading.split("## Upgrading to 2.34.1", 2).last.split("## Upgrading to 2.34.0", 2).first
    release_notes = changelog.split("## 2.34.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes screen, "def actor_label(log, context: nil, actors: nil)"
    assert_includes notes, "Admin activity logs Actor column"
    assert_includes notes, "display_name_for"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2341"
    assert_includes readme, "Admin activity logs Actor column"
    assert_includes release_notes, "## 2.34.1 - 2026-12-22"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2341"
    refute_includes changelog, "## Unreleased"
    refute_includes changelog, "docs/UPGRADING.md#unreleased"
    refute_includes upgrading, "## Unreleased"
    refute_includes readme, "docs/UPGRADING.md#unreleased"
    assert_includes changelog, "compare/v2.34.0...v2.34.1"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.34.1") < changelog.index("## 2.34.0")
  end

  def test_docs_cover_the_2_34_0_request_free_admin_paths
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    admin = File.read(File.join(ROOT, "lib/recording_studio_admin.rb"))
    notes = upgrading.split("## Upgrading to 2.34.0", 2).last.split("## Upgrading to 2.33.1", 2).first
    release_notes = changelog.split("## 2.33.1", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes admin, "def screen_path(key, surface: nil, **query)"
    assert_includes admin, "def section_path(key, surface: nil, **query)"
    assert_includes notes, "RecordingStudioAdmin.screen_path"
    assert_includes notes, "RecordingStudioAdmin.section_path"
    assert_includes notes, "return `nil`"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2340"
    assert_includes readme, "RecordingStudioAdmin.screen_path"
    assert_includes release_notes, "## 2.34.0 - 2026-12-22"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2340"
    refute_includes changelog, "## Unreleased"
    refute_includes changelog, "docs/UPGRADING.md#unreleased"
    refute_includes upgrading, "## Unreleased"
    refute_includes readme, "docs/UPGRADING.md#unreleased"
    assert_includes changelog, "compare/v2.33.1...v2.34.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.34.0") < changelog.index("## 2.33.1")
  end

  def test_docs_cover_the_2_33_1_admin_home_menu_modal
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    home = File.read(File.join(ROOT, "app/views/recording_studio_admin/home/show.html.erb"))
    notes = upgrading.split("## Upgrading to 2.33.1", 2).last.split("## Upgrading to 2.33.0", 2).first
    release_notes = changelog.split("## 2.33.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes home, 'data: { modal_id: "admin-menu" }'
    assert_includes home, 'id: "admin-menu"'
    assert_includes home, "src: preserve_anchor_url(menu_path)"
    refute_includes home, "href: preserve_anchor_url(menu_path)"
    assert_includes notes, "admin-menu"
    assert_includes notes, "`GET /admin/menu`"
    assert_includes notes, "copied"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2331"
    assert_includes readme, "admin-menu"
    assert_includes release_notes, "## 2.33.1 - 2026-12-22"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2331"
    refute_includes changelog, "## Unreleased"
    refute_includes changelog, "docs/UPGRADING.md#unreleased"
    refute_includes upgrading, "## Unreleased"
    refute_includes readme, "docs/UPGRADING.md#unreleased"
    assert_includes changelog, "compare/v2.33.0...v2.33.1"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.33.1") < changelog.index("## 2.33.0")
  end

  def test_docs_cover_the_2_33_0_admin_home_widgets
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    home = File.read(File.join(ROOT, "app/views/recording_studio_admin/home/show.html.erb"))
    menu = File.read(File.join(ROOT, "app/views/recording_studio_admin/menu/show.html.erb"))
    routes = File.read(File.join(ROOT, "config/routes.rb"))
    notes = upgrading.split("## Upgrading to 2.33.0", 2).last.split("## Upgrading to 2.32.0", 2).first
    release_notes = changelog.split("## 2.32.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes home, "recording_studio_admin/home/widgets_frame"
    assert_includes home, "manage_widgets"
    assert_includes menu, 'turbo_frame_tag "admin-home", target: "_top"'
    assert_includes routes, 'get "menu", to: "menu#show"'
    assert_includes notes, "`GET /admin` is the admin home"
    assert_includes notes, "`GET /admin/menu`"
    assert_includes notes, "AdminHomeWidget"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2330"
    assert_includes readme, "AdminHomeWidget"
    assert_includes release_notes, "## 2.33.0 - 2026-12-22"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2330"
    refute_includes changelog, "## Unreleased"
    refute_includes changelog, "docs/UPGRADING.md#unreleased"
    refute_includes upgrading, "## Unreleased"
    refute_includes readme, "docs/UPGRADING.md#unreleased"
    assert_includes changelog, "compare/v2.32.0...v2.33.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.33.0") < changelog.index("## 2.32.0")
  end

  def test_docs_cover_the_2_32_0_admin_menu_modal
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    home = File.read(File.join(ROOT, "app/views/recording_studio_admin/menu/show.html.erb"))
    row = File.read(File.join(ROOT, "app/views/recording_studio_admin/menu/_row.html.erb"))
    search = File.read(File.join(ROOT, "app/javascript/recording_studio_admin/controllers/home_search_controller.js"))
    notes = upgrading.split("## Upgrading to 2.32.0", 2).last.split("## Upgrading to 2.31.0", 2).first
    release_notes = changelog.split("## 2.31.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes home, "FlatPack::Modal::Screen"
    assert_includes home, 'turbo_frame_tag "admin-home", target: "_top"'
    assert_includes row, 'turbo_frame: "_top"'
    assert_includes search, "syncsAddressBar"
    assert_includes notes, "FlatPack::Modal::Screen"
    assert_includes notes, "admin-home"
    assert_includes notes, "body_height_mode: :fixed"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2320"
    assert_includes readme, "navigable: true"
    assert_includes readme, "body_height_mode: :fixed"
    assert_includes release_notes, "## 2.32.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2320"
    assert_includes changelog, "compare/v2.31.0...v2.32.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.32.0") < changelog.index("## 2.31.0")
  end

  def test_docs_cover_the_2_31_0_inline_screens
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    concern = [
      File.read(File.join(ROOT, "app/controllers/recording_studio_admin/inline_screen.rb")),
      File.read(File.join(ROOT, "app/controllers/recording_studio_admin/inline_screen_frames.rb"))
    ].join
    helper = File.read(File.join(ROOT, "app/helpers/recording_studio_admin/inline_screen_helper.rb"))
    body = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_body.html.erb"))
    filters = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_filters.html.erb"))
    notes = upgrading.split("## Upgrading to 2.31.0", 2).last.split("## Upgrading to 2.30.0", 2).first
    release_notes = changelog.split("## 2.30.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes concern, "module InlineScreen"
    assert_includes concern, "def recording_studio_admin_inline_screen"
    assert_includes concern, "require_enabled: false"
    assert_includes helper, "def render_recording_studio_admin_screen"
    assert_includes helper, "recording_studio_admin/screens/body"
    assert_includes body, 'render "recording_studio_admin/screens/filters"'
    assert_includes filters, 'render "recording_studio_admin/screens/filter_fields"'
    assert_includes notes, "RecordingStudioAdmin::InlineScreen"
    assert_includes notes, "render_recording_studio_admin_screen"
    assert_includes notes, "request.path"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2310"
    assert_includes readme, "RecordingStudioAdmin::InlineScreen"
    assert_includes readme, "render_recording_studio_admin_screen"
    assert_includes release_notes, "## 2.31.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2310"
    assert_includes changelog, "compare/v2.30.0...v2.31.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.31.0") < changelog.index("## 2.30.0")
  end

  def test_docs_cover_the_2_30_0_overflow_row_filter_bar
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    filters = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_filters.html.erb"))
    notes = upgrading.split("## Upgrading to 2.30.0", 2).last.split("## Upgrading to 2.29.0", 2).first
    release_notes = changelog.split("## 2.29.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes filters, "FlatPack::OverflowRow::Component"
    assert_includes filters, "flex w-max shrink-0 flex-nowrap items-end self-end gap-[var(--overflow-row-gap)]"
    assert_includes filters, 'wrapper_class: "min-w-48 md:min-w-64 flex-none"'
    assert_includes filters, 'class: "!w-auto flex-none self-end"'
    refute_includes filters, "flex-wrap"
    assert_equal 1, filters.scan("OverflowRow::Component").size
    assert_includes notes, "FlatPack::OverflowRow::Component"
    assert_includes notes, "min-w-48"
    assert_includes notes, "md"
    assert_includes notes, "min-w-64"
    assert_includes notes, "screens/_filters.html.erb"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2300"
    assert_includes readme, "FlatPack::OverflowRow"
    assert_includes readme, "min-w-48"
    assert_includes readme, "md:min-w-64"
    assert_includes release_notes, "## 2.30.0"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2300"
    assert_includes changelog, "compare/v2.29.0...v2.30.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.30.0") < changelog.index("## 2.29.0")
  end

  def test_docs_cover_the_2_29_0_screen_widget_carousel
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    screen = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_body.html.erb"))
    section = File.read(File.join(ROOT, "app/views/recording_studio_admin/sections/show.html.erb"))
    helper = File.read(File.join(ROOT, "app/helpers/recording_studio_admin/screen_widget_carousel_helper.rb"))
    notes = upgrading.split("## Upgrading to 2.29.0", 2).last.split("## Upgrading to 2.28.0", 2).first
    release_notes = changelog.split("## 2.28.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes screen, "recording_studio_screen_widget_carousel"
    assert_includes screen, "with_item"
    assert_includes screen, "variant: :compact"
    assert_includes screen, "variant: :card"
    refute_includes screen, "FlatPack::Grid::Component"
    assert_includes section, "FlatPack::Grid::Component"
    assert_includes helper, "side_preview: count > 1"
    assert_includes helper, "bleed: true"
    assert_includes helper, "items_per_view_mobile: 1"
    assert_includes helper, "items_per_view_tablet: 2"
    assert_includes helper, "items_per_view_desktop: 3"
    assert_includes helper, "show_indicators: false"
    assert_includes helper, "show_counter: false"
    assert_includes helper, "show_captions: false"
    assert_includes helper, "show_controls: count > 3"
    assert_includes helper, "--carousel-bleed: var(--layout-content-inset)"
    assert_includes notes, "FlatPack::Carousel::Component"
    assert_includes notes, "side_preview"
    assert_includes notes, "screens/show"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2290"
    assert_includes readme, "Flatpack carousel"
    assert_includes release_notes, "## 2.29.0"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2290"
    assert_includes changelog, "compare/v2.28.0...v2.29.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.29.0") < changelog.index("## 2.28.0")
  end

  def test_docs_cover_the_2_28_0_home_search_trailing_filter
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    home = File.read(File.join(ROOT, "app/views/recording_studio_admin/menu/show.html.erb"))
    controller = File.read(
      File.join(ROOT, "app/javascript/recording_studio_admin/controllers/home_search_controller.js")
    )
    notes = upgrading.split("## Upgrading to 2.28.0", 2).last.split("## Upgrading to 2.27.1", 2).first
    release_notes = changelog.split("## 2.27.1", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes home, "FlatPack::Search::Component"
    assert_includes home, "with_trailing"
    assert_includes home, 'name: "q"'
    assert_includes home, "max_width: :none"
    assert_includes home, "select_tag("
    assert_includes home, "recording_studio.admin.home.filter_label"
    assert_includes home, "recording_studio.admin.home.search_label"
    refute_includes home, "FlatPack::SearchInput::Component"
    refute_includes home, "FlatPack::ButtonGroup::Component"
    refute_includes home, "items:"
    refute_includes home, "search_url:"
    assert_includes controller, "input[name='q']"
    assert_includes controller, "hasTypeTarget"
    refute_includes controller, "typeButton"
    refute_includes controller, "fetch("
    assert_includes notes, ">= 0.5.10"
    assert_includes notes, "v0.5.10"
    assert_includes notes, "with_trailing"
    assert_includes notes, "home/show"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2280"
    assert_includes readme, "Flatpack tag `v0.5.42` (`~> 0.5`)"
    assert_includes readme, "FlatPack `>= 0.5.10`"
    assert_includes release_notes, "## 2.28.0"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2280"
    assert_includes changelog, "compare/v2.27.1...v2.28.0"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.28.0") < changelog.index("## 2.27.1")
  end

  def test_docs_cover_the_2_27_1_page_nav_button_size
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    partial = File.read(File.join(ROOT, "app/views/recording_studio_admin/shared/_page_nav.html.erb"))
    notes = upgrading.split("## Upgrading to 2.27.1", 2).last.split("## Upgrading to 2.27.0", 2).first
    release_notes = changelog.split("## 2.27.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes partial, "primary: { style: :ghost, size: :md }"
    assert_includes partial, "secondary: { style: :ghost, size: :md }"
    assert_includes partial, "destructive: { style: :ghost, size: :md }"
    refute_includes partial, "size: :sm"
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes notes, "size: :md"
    assert_includes notes, "size: :sm"
    assert_includes notes, "shared/_page_nav"
    assert_includes notes, "default layout"
    assert_includes notes, "v0.3.8"
    assert_includes notes, ">= 0.2.4"
    assert_includes notes, "No host action is needed."
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2271"
    assert_includes readme, "size: :md"
    assert_includes readme, "Flatpack tag `v0.3.8`"
    assert_includes release_notes, "## 2.27.1"
    assert_includes release_notes, "### Fixed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2271"
    assert_includes changelog, "compare/v2.27.0...v2.27.1"
    assert_includes changelog, "compare/v2.35.0...HEAD"
    assert changelog.index("## 2.27.1") < changelog.index("## 2.27.0")
  end

  def test_docs_cover_the_2_27_0_admin_home_search
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    home = File.read(File.join(ROOT, "app/views/recording_studio_admin/menu/show.html.erb"))
    controller = File.read(
      File.join(ROOT, "app/javascript/recording_studio_admin/controllers/home_search_controller.js")
    )
    notes = upgrading.split("## Upgrading to 2.27.0", 2).last.split("## Upgrading to 2.26.0", 2).first
    release_notes = changelog.split("## 2.26.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes home, 'data-controller="recording-studio-admin--home-search"'
    assert_includes home, "recording_studio.admin.home.search_label"
    assert_includes home, "recording_studio.admin.home.results_count"
    assert_includes home, 'aria: { live: "polite", atomic: "true" }'
    refute_includes home, "flat-pack--auto-submit"
    assert_includes controller, "history.replaceState"
    refute_includes controller, "fetch("
    refute_includes controller, "requestSubmit"
    assert_includes notes, "No host action is needed."
    assert_includes notes, "home/show"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2270"
    assert_includes readme, "No host action is needed."
    assert_includes release_notes, "## 2.27.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2270"
    assert_includes changelog, "compare/v2.26.0...v2.27.0"
    assert_includes changelog, "compare/v2.27.0...v2.27.1"
    assert changelog.index("## 2.27.0") < changelog.index("## 2.26.0")
  end

  def test_docs_cover_the_2_26_0_within_column
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    within_filter = File.read(File.join(ROOT, "lib/recording_studio_admin/filters/within_filter.rb"))
    screen_scope = File.read(File.join(ROOT, "lib/recording_studio_admin/screen_scope.rb"))
    catalog = File.read(File.join(ROOT, "lib/recording_studio_admin/within_catalog.rb"))
    notes = upgrading.split("## Upgrading to 2.26.0", 2).last.split("## Upgrading to 2.25.1", 2).first
    release_notes = changelog.split("## 2.25.1", 2).first
    narrow = catalog.split("def self.narrow").last.split("def self.within_definitions").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes within_filter, "within_column"
    assert_includes within_filter, "options[:column]"
    assert_includes screen_scope, "column must be a Symbol or String"
    assert_includes narrow, "where(id:"
    assert_includes notes, "column: :recording_id"
    assert_includes notes, "WithinLogFilter"
    assert_includes notes, "previous-period"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2260"
    assert_includes readme, "column: :recording_id"
    assert_includes readme, "WithinLogFilter"
    assert_includes release_notes, "## 2.26.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2260"
    assert_includes changelog, "compare/v2.25.1...v2.26.0"
    assert_includes changelog, "compare/v2.26.0...v2.27.0"
    assert changelog.index("## 2.26.0") < changelog.index("## 2.25.1")
  end

  def test_docs_cover_the_2_25_1_admin_home_frame_target
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    home = File.read(File.join(ROOT, "app/views/recording_studio_admin/menu/show.html.erb"))
    notes = upgrading.split("## Upgrading to 2.25.1", 2).last.split("## Upgrading to 2.25.0", 2).first
    release_notes = changelog.split("## 2.25.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes home, 'turbo_frame_tag "admin-home", target: "_top"'
    assert_includes home, 'data-turbo-frame="<%= search_frame %>"'
    assert_includes File.read(File.join(ROOT, "app/controllers/recording_studio_admin/menu_controller.rb")),
                    'HOME_FRAME_ID = "admin-home"'
    assert_includes notes, 'target="_top"'
    assert_includes notes, "data-turbo-frame"
    assert_includes notes, "admin-home"
    assert_includes notes, "home/show"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2251"
    assert_includes readme, 'target="_top"'
    assert_includes release_notes, "## 2.25.1"
    assert_includes release_notes, "### Fixed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2251"
    assert_includes changelog, "compare/v2.25.0...v2.25.1"
    assert_includes changelog, "compare/v2.25.1...v2.26.0"
    assert changelog.index("## 2.25.1") < changelog.index("## 2.25.0")
  end

  def test_docs_cover_the_2_25_0_screen_widget_view_variant
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    screen = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_body.html.erb"))
    controller = File.read(File.join(ROOT, "app/controllers/recording_studio_admin/screen_widgets_controller.rb"))
    helper = File.read(File.join(ROOT, "app/helpers/recording_studio_admin/widget_rendering_helper.rb"))
    section_source = File.read(File.join(ROOT, "lib/recording_studio_admin/section.rb"))
    dummy_screen = File.read(File.join(ROOT, "test/dummy/app/admin/users/user_activity/screen.rb"))
    notes = upgrading.split("## Upgrading to 2.25.0", 2).last.split("## Upgrading to 2.24.0", 2).first
    release_notes = changelog.split("## 2.24.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes section_source, "def self.screen_render_variant"
    assert_includes screen, "screen_render_variant"
    assert_includes screen, "variant: :card"
    assert_includes screen, "variant: :compact"
    assert_includes controller, "screen_render_variant"
    refute_includes controller, '== "compact"'
    assert_includes helper, "screen_render_variant"
    assert_includes dummy_screen, 'widget "widgets.user_activity.active_users", view_variant: :card'
    assert_includes notes, ":card"
    assert_includes notes, ":compact"
    assert_includes notes, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2250"
    assert_includes readme, "view_variant: :card"
    assert_includes release_notes, "## 2.25.0"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2250"
    assert_includes changelog, "compare/v2.24.0...v2.25.0"
    assert_includes changelog, "compare/v2.25.0...v2.25.1"
    assert changelog.index("## 2.25.0") < changelog.index("## 2.24.0")
  end

  def test_docs_cover_the_2_25_0_section_access_avatars
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    section_definition = File.read(File.join(ROOT, "lib/recording_studio_admin/section.rb"))
    show = File.read(File.join(ROOT, "app/views/recording_studio_admin/sections/show.html.erb"))
    jobs = File.read(File.join(ROOT, "test/dummy/app/admin/jobs/section.rb"))
    section = upgrading.split("## Upgrading to 2.25.0", 2).last.split("## Upgrading to 2.24.0", 2).first
    release_notes = changelog.split("## 2.24.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes section_definition, "def access_avatars"
    assert_includes show, "@section.access_avatars"
    assert_includes jobs, "access_avatars false"
    assert_includes section, "access_avatars false"
    assert_includes section, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2250"
    assert_includes readme, "access_avatars false"
    assert_includes release_notes, "## 2.25.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2250"
    assert_includes changelog, "compare/v2.24.0...v2.25.0"
    assert_includes changelog, "compare/v2.25.0...v2.25.1"
    assert changelog.index("## 2.25.0") < changelog.index("## 2.24.0")
  end

  def test_docs_cover_the_2_25_0_filter_skip_if
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    filter_definition = File.read(File.join(ROOT, "lib/recording_studio_admin/definitions/filter_definition.rb"))
    section = upgrading.split("## Upgrading to 2.25.0", 2).last.split("## Upgrading to 2.24.0", 2).first
    release_notes = changelog.split("## 2.24.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes filter_definition, "options[:skip_if]"
    assert_includes section, "skip_if:"
    assert_includes section, "filter_value"
    assert_includes section, "previous-period"
    assert_includes section, "DateRangeFilter#apply"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2250"
    assert_includes readme, "skip_if:"
    assert_includes release_notes, "## 2.25.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2250"
    assert_includes changelog, "compare/v2.24.0...v2.25.0"
    assert_includes changelog, "compare/v2.25.0...v2.25.1"
    assert changelog.index("## 2.25.0") < changelog.index("## 2.24.0")
  end

  def test_docs_cover_the_2_24_0_compact_count_chart_ticks
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    presenter = File.read(File.join(ROOT, "lib/recording_studio_admin/widgets/presenter.rb"))
    chart = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_chart.html.erb"))
    section = upgrading.split("## Upgrading to 2.24.0", 2).last.split("## Upgrading to 2.23.0", 2).first
    release_notes = changelog.split("## 2.23.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes presenter, "def self.compact_ticks?"
    assert_includes presenter, "def compact_ticks?"
    assert_includes chart, "compact_ticks: RecordingStudioAdmin::Widgets::Presenter.compact_ticks?"
    assert_includes section, "compact_ticks"
    assert_includes section, "2.4K"
    assert_includes section, ">= 0.2.4"
    assert_includes section, "v0.2.4"
    assert_includes section, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2240"
    assert_includes readme, "Flatpack `>= 0.2.4`"
    assert_includes release_notes, "## 2.24.0"
    assert_includes release_notes, "### Changed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2240"
    assert_includes changelog, "compare/v2.23.0...v2.24.0"
    assert_includes changelog, "compare/v2.24.0...v2.25.0"
    assert changelog.index("## 2.24.0") < changelog.index("## 2.23.0")
  end

  def test_docs_cover_the_2_23_0_admin_home_and_links
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    routes = File.read(File.join(ROOT, "config/routes.rb"))
    home = File.read(File.join(ROOT, "app/controllers/recording_studio_admin/menu_controller.rb"))
    sections = File.read(File.join(ROOT, "app/controllers/recording_studio_admin/sections_controller.rb"))
    locale = File.read(File.join(ROOT, "config/locales/en.yml"))
    section = upgrading.split("## Upgrading to 2.23.0", 2).last.split("## Upgrading to 2.22.0", 2).first
    release_notes = changelog.split("## 2.22.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes routes, 'root "home#show"'
    assert_includes routes, 'get "sections", to: "menu#show", as: :sections'
    refute_includes routes, "sections#index"
    assert_includes home, "include: %i[sections screens links]"
    refute_includes sections, "def index"
    assert_includes locale, "home:"
    refute_includes locale, "sections:\n        index:"
    assert_includes section, "register_link"
    assert_includes section, "visible_if"
    assert_includes section, "does not protect"
    assert_includes section, "recording_studio.admin.home"
    assert_includes section, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2230"
    assert_includes readme, "register_link"
    assert_includes release_notes, "## 2.23.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2230"
    assert_includes changelog, "compare/v2.22.0...v2.23.0"
    assert_includes changelog, "compare/v2.23.0...v2.24.0"
    assert changelog.index("## 2.23.0") < changelog.index("## 2.22.0")
  end

  def test_docs_cover_the_2_22_0_unit_prefix
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    widget = File.read(File.join(ROOT, "app/views/recording_studio_admin/shared/_widget.html.erb"))
    presenter = File.read(File.join(ROOT, "lib/recording_studio_admin/widgets/presenter.rb"))
    section = upgrading.split("## Upgrading to 2.22.0", 2).last.split("## Upgrading to 2.21.1", 2).first
    release_notes = changelog.split("## 2.21.1", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes presenter, "def unit_prefix"
    assert_includes presenter, "def with_unit_prefix"
    assert_includes widget, "presenter.full_metric_value"
    assert_includes widget, "FlatPack::Text::Component.new"
    assert_includes widget, 'icon: "arrow-up-right"'
    refute_includes widget, 't("recording_studio.admin.widgets.more"'
    assert_includes section, "unit_prefix"
    assert_includes section, "$3.4K"
    assert_includes section, "-$3.4K"
    assert_includes section, "Flatpack Text"
    assert_includes section, "There is no compatibility shim."
    assert_includes readme, "metadata[:unit_prefix]"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2220"
    assert_includes release_notes, "## 2.22.0"
    assert_includes release_notes, "### Added"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2220"
    assert_includes changelog, "compare/v2.21.1...v2.22.0"
    assert_includes changelog, "compare/v2.22.0...v2.23.0"
    assert changelog.index("## 2.22.0") < changelog.index("## 2.21.1")
  end

  def test_docs_cover_the_2_21_1_widget_open_button
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    widget = File.read(File.join(ROOT, "app/views/recording_studio_admin/shared/_widget.html.erb"))
    section = upgrading.split("## Upgrading to 2.21.1", 2).last.split("## Upgrading to 2.21.0", 2).first
    release_notes = changelog.split("## 2.21.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes widget, 'icon: "arrow-up-right"'
    assert_includes widget, "icon_only: true"
    assert_includes widget, "style: :ghost"
    assert_includes widget, "size: :xs"
    refute_includes widget, 't("recording_studio.admin.widgets.more"'
    assert_includes section, "arrow-up-right"
    assert_includes section, "icon-only"
    assert_includes section, "widgets.more"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2211"
    assert_includes release_notes, "## 2.21.1"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2211"
    assert_includes changelog, "compare/v2.21.0...v2.21.1"
    assert_includes changelog, "compare/v2.21.1...v2.22.0"
    assert changelog.index("## 2.21.1") < changelog.index("## 2.21.0")
  end

  def test_docs_cover_the_2_21_0_search_home
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    routes = File.read(File.join(ROOT, "config/routes.rb"))
    surface = File.read(File.join(ROOT, "lib/recording_studio_admin/surface.rb"))
    context = File.read(File.join(ROOT, "lib/recording_studio_admin/context.rb"))
    controller = File.read(File.join(ROOT, "app/controllers/recording_studio_admin/sections_controller.rb"))
    dummy_routes = File.read(File.join(ROOT, "test/dummy/config/routes.rb"))
    section = upgrading.split("## Upgrading to 2.21.0", 2).last.split("## Upgrading to 2.20.1", 2).first
    release_notes = changelog.split("## 2.20.1", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes routes, 'root "home#show"'
    assert_includes routes, 'get "sections", to: "menu#show", as: :sections'
    refute_includes routes, 'root "sections#show"'
    refute_includes surface, "root_section"
    refute_includes context, "root_admin_section_key"
    refute_includes controller, "root_admin_section_key"
    refute_includes dummy_routes, "root_section"
    assert_includes section, "sections search page"
    assert_includes section, "root_section"
    assert_includes section, "There is no compatibility shim."
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2210"
    refute_includes readme, "root_section:"
    assert_includes release_notes, "## 2.21.0"
    assert_includes release_notes, "### Removed"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2210"
    assert_includes changelog, "compare/v2.20.1...v2.21.0"
    assert_includes changelog, "compare/v2.21.0...v2.21.1"
    assert changelog.index("## 2.21.0") < changelog.index("## 2.20.1")
  end

  def test_docs_cover_the_2_20_0_dependency_bump
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    section = upgrading.split("## Upgrading to 2.20.0", 2).last.split("## Upgrading to 2.19.1", 2).first
    release_notes = changelog.split("## 2.19.1", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    refute_includes gemspec, 'flat_pack", "~> 0.2"'
    assert_includes section, "v7.8.0"
    assert_includes section, "v0.2.0"
    assert_includes section, "v0.58.0"
    assert_includes section, "v0.8.0"
    assert_includes section, "does not include the 7.4, 7.5, or 7.7 migrations"
    assert_includes section, "Host apps MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not"
    flat_pack_note = "flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual " \
                     "`flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration"
    assert_includes section, flat_pack_note
    assert_includes release_notes, "## 2.20.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2200"
    assert_includes release_notes,
                    "Host apps MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not"
    assert_includes release_notes, flat_pack_note
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2200"
    assert_includes changelog, "compare/v2.19.1...v2.20.0"
    assert_includes changelog, "compare/v2.20.0...v2.20.1"
    assert changelog.index("## 2.20.0") < changelog.index("## 2.19.1")
  end

  def test_docs_cover_the_2_20_1_sections_index_flatpack_type
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    home_show = File.read(
      File.join(ROOT, "app/views/recording_studio_admin/menu/show.html.erb")
    )
    home_row = File.read(
      File.join(ROOT, "app/views/recording_studio_admin/menu/_row.html.erb")
    )
    section = upgrading.split("## Upgrading to 2.20.1", 2).last.split("## Upgrading to 2.20.0", 2).first
    release_notes = changelog.split("## 2.20.0", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes section, "FlatPack::Heading"
    assert_includes section, "FlatPack::Text"
    assert_includes section, "level: :h3"
    assert_includes section, "i18n keys are unchanged"
    assert_includes section, "no configuration change"
    assert_includes release_notes, "## 2.20.1"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2201"
    assert_includes release_notes, "Flatpack Heading"
    assert_includes release_notes, "Flatpack Text"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2201"
    assert_includes changelog, "compare/v2.20.0...v2.20.1"
    assert_includes changelog, "compare/v2.20.1...v2.21.0"
    assert changelog.index("## 2.20.1") < changelog.index("## 2.20.0")
    assert_includes home_row, "FlatPack::Badge::Component.new"
    assert_includes home_show, "FlatPack::Text::Component.new"
    refute_includes home_show, "FlatPack::Heading::Component.new"
    refute_includes home_row, "FlatPack::Heading::Component.new"
    assert_includes home_show, "recording_studio.admin.home.empty_search"
    assert_includes home_show, "recording_studio.admin.home.empty_sections"
    refute_includes home_show, "uppercase tracking-wide"
  end

  def test_docs_cover_the_2_19_1_dependency_bump
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    section = upgrading.split("## Upgrading to 2.19.1", 2).last.split("## Upgrading to 2.19.0", 2).first
    release_notes = changelog.split("## 2.19.0").first
    migrations = Dir[File.join(ROOT, "test/dummy/db/migrate/*")].join("\n")

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio", ">= 7.0.0", "< 8.0"'
    assert_includes gemspec, 'recording_studio_accessible", ">= 0.43.1", "< 2.0"'
    assert_includes gemspec, 'recording_studio_logs", ">= 0.4.1", "< 2.0"'
    assert_includes gemspec, 'recording_studio_trashable", ">= 0.16.1", "< 2.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    refute_includes gemspec, 'recording_studio", "7.7.2"'
    assert_includes gemfile, 'gem "recording_studio", "~> 7.8", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                             'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                             'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                             'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes gemfile, 'view_component", "~> 4.20"'
    refute_includes gemfile, 'view_component", "4.20.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio", "~> 7.8", ' \
                                   'github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                                   'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                                   'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                                   'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                                   'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_exportable", "~> 0.8", ' \
                                   'github: "bowerbird-app/RecordingStudio_exportable", tag: "v0.8.1"'
    assert_includes dummy_gemfile, 'gem "recording_studio_root_switchable", "~> 0.23", ' \
                                   'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.23.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_cache", "~> 0.11", ' \
                                   'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    assert_includes dummy_gemfile, 'view_component", "~> 4.20"'
    assert_includes dummy_gemfile, 'simplecov", "~> 1.1"'
    refute_includes dummy_gemfile, 'simplecov", "1.1.1"'
    assert_includes section, "Host apps MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations"
    assert_includes section, "20261116230000_add_recording_studio_recordings_root_type_creation_index"
    assert_includes section, "20261117120000_enforce_recording_studio_recording_root_invariant"
    assert_includes section, "20261117200000_replace_recording_studio_recordings_root_index"
    assert_includes section, "does not include the 7.4, 7.5, or 7.7 migrations"
    refute_includes migrations, "add_recording_studio_recordings_root_type_creation_index"
    refute_includes migrations, "enforce_recording_studio_recording_root_invariant"
    refute_includes migrations, "replace_recording_studio_recordings_root_index"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2191"
    assert_includes readme, "RecordingStudioTrashable `>= 0.16.1, < 2.0`"
    assert_includes readme, "Host apps MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations"
    assert_includes release_notes, "## 2.19.1"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2191"
    assert_includes release_notes, "Host apps MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations"
    assert_includes changelog, "compare/v2.19.0...v2.19.1"
    assert changelog.index("## 2.19.1") < changelog.index("## 2.19.0")
  end

  def test_docs_cover_the_2_19_0_select_filter_default
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    select_filter = File.read(File.join(ROOT, "lib/recording_studio_admin/filters/select_filter.rb"))
    section = upgrading.split("## Upgrading to 2.19.0", 2).last.split("## Upgrading to 2.18.0", 2).first
    release_notes = changelog.split("## 2.18.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes select_filter, "options[:default]"
    assert_includes select_filter, "param_absent?"
    assert_includes section, "default: \"open\""
    assert_includes section, "blank param"
    assert_includes section, "additive feat, not feat!"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2190"
    assert_includes readme, "default: \"open\""
    assert_includes release_notes, "## 2.19.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2190"
    assert changelog.index("## 2.19.0") < changelog.index("## 2.18.0")
  end

  def test_docs_cover_the_2_18_0_dependency_caps
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    section = upgrading.split("## Upgrading to 2.18.0", 2).last.split("## Upgrading to 2.17.0", 2).first
    release_notes = changelog.split("## 2.17.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio", ">= 7.0.0", "< 8.0"'
    assert_includes gemspec, 'recording_studio_accessible", ">= 0.43.1", "< 2.0"'
    assert_includes gemspec, 'recording_studio_logs", ">= 0.4.1", "< 2.0"'
    assert_includes gemspec, 'recording_studio_trashable", ">= 0.16.1", "< 2.0"'
    refute_includes gemspec, 'recording_studio_trashable", ">= 0.16.1", "< 1.0"'
    assert_includes section, ">= 7.0.0, < 8.0"
    assert_includes section, ">= 0.43.1, < 2.0"
    assert_includes section, ">= 0.4.1, < 2.0"
    assert_includes section, ">= 0.16.1, < 2.0"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2180"
    assert_includes release_notes, "## 2.18.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2180"
    assert changelog.index("## 2.18.0") < changelog.index("## 2.17.0")
  end

  def test_docs_cover_the_2_17_0_audit_filter_and_csrf
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    initializer = File.read(File.join(ROOT, "lib/generators/recording_studio_admin/install/templates",
                                      "recording_studio_admin_initializer.rb"))
    configuration = File.read(File.join(ROOT, "lib/recording_studio_admin/configuration.rb"))
    controller = File.read(File.join(ROOT, "app/controllers/recording_studio_admin/application_controller.rb"))
    section = upgrading.split("## Upgrading to 2.17.0", 2).last.split("## Upgrading to 2.16.0", 2).first
    release_notes = changelog.split("## 2.16.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes configuration, "audit_filtered_attributes"
    assert_includes initializer, "config.audit_filtered_attributes"
    assert_includes controller, "protect_from_forgery with: :exception"
    assert_includes section, "audit_filtered_attributes"
    assert_includes section, "[FILTERED]"
    assert_includes section, "filter_parameters"
    assert_includes section, "protect_from_forgery"
    assert_includes section, "X-CSRF-Token"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2170"
    assert_includes release_notes, "## 2.17.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2170"
    assert changelog.index("## 2.17.0") < changelog.index("## 2.16.0")
  end

  def test_docs_cover_the_2_16_0_root_creation
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    resolver = File.read(File.join(ROOT, "lib/recording_studio_admin/section_recording_resolver.rb"))
    template = File.read(File.join(ROOT, "lib/generators/recording_studio_admin/admin_root/templates",
                                   "app/controllers/admin/base_controller.rb"))
    section = upgrading.split("## Upgrading to 2.16.0", 2).last.split("## Upgrading to 2.15.0", 2).first
    release_notes = changelog.split("## 2.15.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio", ">= 7.0.0", "< 8.0"'
    assert_includes gemspec, 'recording_studio_accessible", ">= 0.43.1", "< 2.0"'
    assert_includes gemspec, 'recording_studio_trashable", ">= 0.16.1", "< 2.0"'
    assert_includes gemfile, 'gem "recording_studio", "~> 7.8", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                             'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                             'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio", "~> 7.8", ' \
                                   'github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                                   'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                                   'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_root_switchable", "~> 0.23", ' \
                                   'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.23.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_exportable", "~> 0.8", ' \
                                   'github: "bowerbird-app/RecordingStudio_exportable", tag: "v0.8.1"'
    assert_includes dummy_gemfile, 'gem "recording_studio_cache", "~> 0.11", ' \
                                   'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    assert_includes resolver, "create_root_recording!"
    assert_includes resolver, "section parent recording is missing"
    assert_includes template, "RecordingStudio.root_recording_for(admin_root)"
    assert_includes template, "RecordingStudio.create_root_recording!(admin_root, actor: actor)"
    assert_includes section, "create_root_recording!"
    assert_includes section, "root_recording: nil"
    assert_includes section, "AuthorizationFailed"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2160"
    assert_includes readme, "RecordingStudio `v7.17.0` (`~> 7.8`)"
    assert_includes release_notes, "## 2.16.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2160"
    assert changelog.index("## 2.16.0") < changelog.index("## 2.15.0")
  end

  def test_docs_cover_the_2_15_0_admin_root
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    blast_radius = File.read(File.join(ROOT, "lib/recording_studio_admin/blast_radius.rb"))
    configuration = File.read(File.join(ROOT, "lib/recording_studio_admin/configuration.rb"))
    initializer = File.read(File.join(ROOT, "test/dummy/config/initializers/recording_studio_accessible.rb"))
    admin_initializer = File.read(File.join(ROOT, "test/dummy/config/initializers/recording_studio_admin.rb"))
    install_template = File.read(File.join(ROOT, "lib/generators/recording_studio_admin/install/templates",
                                           "recording_studio_admin_initializer.rb"))
    section = upgrading.split("## Upgrading to 2.15.0", 2).last.split("## Upgrading to 2.14.0", 2).first
    release_notes = changelog.split("## 2.14.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio_accessible", ">= 0.43.1", "< 2.0"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                             'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                                   'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes blast_radius, "RecordingStudioAccessible.admin_root(context: context)"
    assert_includes blast_radius, "RecordingStudioAccessible.admin?"
    refute_includes configuration, "site_admin_recording_resolver"
    refute_includes blast_radius, "site_admin_recording"
    assert_includes initializer, "config.admin_root_resolver"
    assert_includes admin_initializer, "RecordingStudioAccessible.admin_root(context: context)"
    refute_includes admin_initializer, "site_admin_recording_resolver"
    assert_includes install_template, "config.admin_root_resolver"
    assert_includes section, "admin_root_resolver"
    assert_includes section, "RecordingStudioAccessible.admin?"
    refute_includes section, "site admin"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2150"
    assert_includes readme, "config.admin_root_resolver"
    refute_includes readme.split("## Access, enablement", 2).last, "site_admin_recording_resolver"
    assert_includes release_notes, "## 2.15.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2150"
    assert changelog.index("## 2.15.0") < changelog.index("## 2.14.0")
  end

  def test_docs_cover_the_2_14_0_kept_recordings
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    resolver = File.read(File.join(ROOT, "lib/recording_studio_admin/section_recording_resolver.rb"))
    scoped = File.read(File.join(ROOT, "lib/recording_studio_admin/scoped_recordings.rb"))
    release_notes = changelog.split("## 2.13.1").first
    section = upgrading.split("## Upgrading to 2.14.0", 2).last.split("## Upgrading to 2.13.1", 2).first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio", ">= 7.0.0", "< 8.0"'
    assert_includes gemspec, 'recording_studio_trashable", ">= 0.16.1", "< 2.0"'
    assert_includes gemspec, 'recording_studio_accessible", ">= 0.43.1", "< 2.0"'
    assert_includes gemfile, 'gem "recording_studio", "~> 7.8", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                             'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                             'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio", "~> 7.8", ' \
                                   'github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                                   'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                                   'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    refute File.exist?(File.join(ROOT, "test/dummy/config/initializers/recording_studio_trashable_kept_sql.rb"))
    assert_includes resolver, "unscoped.kept"
    refute_includes resolver, "column_names"
    refute_includes resolver, "recording_studio_trashable_"
    refute_includes scoped, "recording_studio_trashable_"
    refute_includes scoped, "trashed_at"
    assert_includes section, "RecordingStudio::Recording.kept.find_by(recordable: admin_root)"
    assert_includes section, "unscoped.kept"
    assert_includes section, "v0.16.0"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2140"
    assert_includes readme, "RecordingStudio::Recording.kept"
    assert_includes release_notes, "## 2.14.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2140"
    assert changelog.index("## 2.14.0") < changelog.index("## 2.13.1")
  end

  def test_docs_cover_the_2_13_1_destructive_confirmation
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    release_notes = changelog.split("## 2.13.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes upgrading, "## Upgrading to 2.13.1"
    assert_includes upgrading, "Are you sure?"
    section = upgrading.split("## Upgrading to 2.13.1", 2).last.split("## Upgrading to 2.13.0", 2).first
    assert_includes section, "method: :delete"
    assert_includes section, "confirm: \"Archive this row?\""
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2131"
    assert_includes readme, "Are you sure?"
    assert_includes release_notes, "## 2.13.1"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2131"
    assert changelog.index("## 2.13.1") < changelog.index("## 2.13.0")
  end

  def test_docs_cover_the_2_13_0_select_filter_labels
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    filter_fields = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_filter_fields.html.erb"))
    release_notes = changelog.split("## 2.12.1").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes upgrading, "## Upgrading to 2.13.0"
    assert_includes upgrading, "blank_label:"
    assert_includes upgrading, "humanize_options: false"
    assert_includes filter_fields, "blank_label: filter.options[:blank_label]"
    assert_includes filter_fields, "humanize: filter.options[:humanize_options] != false"
    assert_includes filter_fields, "filter.options[:placeholder].presence || filter.options[:blank_label].presence"
    section = upgrading.split("## Upgrading to 2.13.0", 2).last.split("## Upgrading to 2.12.1", 2).first
    assert_includes section, "additive feat, not feat!"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2130"
    assert_includes readme, "blank_label: \"All roots\""
    assert_includes readme, "humanize_options: false"
    assert_includes release_notes, "## 2.13.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2130"
    assert changelog.index("## 2.13.0") < changelog.index("## 2.12.1")
  end

  def test_docs_cover_the_2_12_1_hidden_chart_grid
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    release_notes = changelog.split("## 2.12.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes upgrading, "## Upgrading to 2.12.1"
    assert_includes upgrading, "chart_options: { grid: { show: true } }"
    assert_includes upgrading, "grid.show"
    assert_includes upgrading, "Geo charts are unchanged"
    section = upgrading.split("## Upgrading to 2.12.1", 2).last.split("## Upgrading to 2.12.0", 2).first
    assert_includes section, "options { |_context| { grid: { show: true } } }"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2121"
    assert_includes readme, "chart_options: { grid: { show: true } }"
    assert_includes release_notes, "## 2.12.1"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "chart_options: { grid: { show: true } }"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2121"
    assert changelog.index("## 2.12.1") < changelog.index("## 2.12.0")
  end

  def test_docs_cover_the_2_12_0_scoped_screens
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    release_notes = changelog.split("## 2.11.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes upgrading, "## Upgrading to 2.12.0"
    assert_includes upgrading, "scopeable recordable_types:"
    assert_includes upgrading, "scoped_recordings"
    assert_includes upgrading, "scoped_screen_path"
    assert_includes upgrading, "label:"
    assert_includes upgrading, "max_scoped_recordings"
    assert_includes upgrading, "type: :within"
    assert_includes upgrading, "all_label"
    assert_includes upgrading, "within_search_threshold"
    assert_includes upgrading, "additive feat, not feat!"
    section = upgrading.split("## Upgrading to 2.12.0", 2).last.split("## Upgrading to 2.11.0", 2).first
    refute_includes section, "query param `reach`"
    refute_includes section, "`reach` (`self` or `subtree`)"
    refute_includes section, "does not add an item picker"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2120"
    assert_includes readme, "scopeable recordable_types:"
    assert_includes readme, 'filter :person, label: "Who"'
    assert_includes release_notes, "## 2.12.0"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2120"
    assert_includes release_notes, "additive feat, not feat!"
    assert changelog.index("## 2.12.0") < changelog.index("## 2.11.0")
  end

  def test_docs_cover_the_2_11_0_date_axis_labels
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    release_notes = changelog.split("## 2.10.0").first

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes upgrading, "## Upgrading to 2.11.0"
    assert_includes upgrading, "DateAxisLabels.call"
    assert_includes upgrading, "Exact label strings"
    assert_includes upgrading, "RecordingStudio_publications"
    assert_includes upgrading, "Metrics screens"
    assert_includes upgrading, "additive feat, not feat!"
    assert_includes release_notes, "## 2.11.0"
    assert_includes release_notes, "### Upgrade notes"
    assert_includes release_notes, "docs/UPGRADING.md#upgrading-to-2110"
    assert_includes release_notes, "Exact label strings"
    assert_includes release_notes, "RecordingStudio_publications"
    assert_includes release_notes, "Metrics screens"
    assert_includes readme, "2.11.0"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2110"
    assert_includes readme, "DateAxisLabels.call"
    assert_includes readme, "form: :tooltip"
  end

  def test_docs_cover_the_2_10_0_filter_allowed_values_context
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))

    assert_includes version, 'VERSION = "2.35.0"'

    assert_includes upgrading, "## Upgrading to 2.10.0"
    assert_includes upgrading, "allowed_values"
    assert_includes upgrading, "current_root_recording"
    assert_includes upgrading, "Zero-argument callables"
    assert_includes changelog, "## 2.10.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-2100"
    assert_includes changelog, "allowed_values"
    assert_includes readme, "2.10.0"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-2100"
    assert_includes readme, "options: lambda { |context|"
    assert_includes upgrading, "positional zero-arg"
    assert_includes upgrading, "positional one-arg"
    assert_includes upgrading, "Other arities unchanged"
    assert_includes changelog, "Other arities unchanged"
    assert_includes readme, "Other arities unchanged"
    refute_includes upgrading.split("## Upgrading to 2.9.3").first, "keyword"
    refute_includes changelog.split("## 2.9.3").first, "keyword"
  end

  def test_upgrading_doc_covers_the_2_1_0_i18n_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes upgrading, "## Upgrading to 2.1.0"
    assert_includes upgrading, "recording_studio.admin"
    assert_includes upgrading, "config/locales/en.yml"
    assert_includes upgrading, "no prior top-level `recording_studio_admin.*` locale namespace"
    assert_includes upgrading, "No public constants, methods, or helpers"

    assert_includes changelog, "## 2.1.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-210"
    assert_includes changelog, "recording_studio.admin"

    assert_includes readme, "### Interface text"
    assert_includes readme, "recording_studio.admin"
  end

  def test_upgrading_doc_covers_the_2_2_0_i18n_wave_2_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes upgrading, "## Upgrading to 2.2.0"
    assert_includes upgrading, "search_groups"
    assert_includes upgrading, "date_presets"
    assert_includes upgrading, "QUICK_PRESET_LABELS"
    assert_includes upgrading, "default:"

    assert_includes changelog, "## 2.2.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-220"
    assert_includes changelog, "search group headings"
    assert_includes changelog, "date-preset"

    assert_includes readme, "date-preset labels"
    assert_includes readme, "QUICK_PRESET_LABELS"
  end

  def test_upgrading_doc_covers_the_2_7_0_layout_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'view_component", ">= 4.14", "< 5"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                             'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'

    assert_includes upgrading, "## Upgrading to 2.7.0"
    assert_includes upgrading, "config.layout"
    assert_includes upgrading, "flat_pack_page_nav"
    assert_includes upgrading, "register_page_nav"
    assert_includes upgrading, "recording_studio_layout"

    assert_includes changelog, "## 2.7.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-270"
    assert_includes changelog, "engine_layout"

    assert_includes upgrading, "engine_layout"
  end

  def test_upgrading_doc_covers_the_2_8_1_period_and_root_resolver
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    period = File.read(File.join(ROOT, "lib/recording_studio_admin/period.rb"))
    controller = File.read(
      File.join(ROOT, "app/controllers/recording_studio_admin/application_controller.rb")
    )

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes period, "LAST_4_WEEKS_LOOKBACK_DAYS = 27"
    assert_includes controller, "def current_root_recording"

    assert_includes upgrading, "## Upgrading to 2.8.1"
    assert_includes upgrading, "current_root_recording_resolver"
    assert_includes upgrading, "from_duration(4.weeks)"
    assert_includes upgrading, "28 days back"
    assert_includes upgrading, "config.layout"
    assert_includes upgrading, "### Verify the upgrade"

    assert_includes changelog, "## 2.8.1"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-281"
    assert_includes changelog, "last_4_weeks"
    assert_includes changelog, "from_duration(4.weeks)"
    assert_includes changelog, "28 days back"
    assert_includes changelog, "current_root_recording_resolver"

    assert_includes readme, "2.8.1"
    assert_includes readme, "current_root_recording_resolver"
    assert_includes readme, "28 days back"
  end

  def test_docs_cover_the_2_8_2_flatpack_apply_and_preset_name
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    filter_fields = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_filter_fields.html.erb"))
    filters = File.read(File.join(ROOT, "app/views/recording_studio_admin/screens/_filters.html.erb"))
    controller = File.read(
      File.join(ROOT, "app/javascript/recording_studio_admin/controllers/screen_filters_controller.js")
    )

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes filter_fields, "preset_name: filter.preset_param.to_s"
    assert_includes filter_fields, "recording_studio.admin.screens.filters.date_presets.\#{key}"
    refute_includes filter_fields, "hidden_field_tag filter.preset_param"
    refute_includes filters, "queueDateRangeSubmit"
    refute_includes filters, "date-preset-labels-value"
    refute_includes controller, "queueDateRangeSubmit"

    assert_includes upgrading, "## Upgrading to 2.8.2"
    assert_includes upgrading, "preset_name:"
    assert_includes upgrading, "v0.1.341"
    assert_includes upgrading, "date_presets"
    refute_includes upgrading.split("## Upgrading to 2.8.1").first, "0.1.337"
    assert_includes upgrading, "queueDateRangeSubmit"
    assert_includes upgrading, "### Verify the upgrade"

    assert_includes changelog, "## 2.8.2"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-282"
    assert_includes changelog, "preset_name:"
    assert_includes changelog, "flat-pack--flatpack-date-picker:apply"

    assert_includes readme, "2.8.2"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-282"
  end

  def test_docs_cover_the_2_9_2_fail_closed_writes
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    resolver = File.read(File.join(ROOT, "lib/recording_studio_admin/section_recording_resolver.rb"))
    audit = File.read(File.join(ROOT, "lib/recording_studio_admin/admin_action_audit.rb"))
    initializer = File.read(File.join(ROOT, "test/dummy/config/initializers/recording_studio.rb"))
    seeds = File.read(File.join(ROOT, "test/dummy/db/seeds.rb"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes resolver, "actor: @context.current_actor"
    assert_includes audit, "attributes[:actor] = @context.current_actor unless attributes.key?(:actor)"
    assert_includes initializer, "config.authorize_write"
    assert_includes initializer, "RecordingStudioAccessible.authorized?"
    refute_match(/authorize_write\s*=\s*->\(actor:, \*\*\) \{ actor\.present\? \}/, initializer)
    refute_includes initializer, "allow_unauthorized_writes = true"
    assert_includes seeds, "actor: actor"

    assert_includes upgrading, "## Upgrading to 2.9.2"
    assert_includes upgrading, "AuthorizationError"
    assert_includes upgrading, "ActorRequired"
    assert_includes upgrading, "authorize_write"
    assert_includes changelog, "## 2.9.2"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-292"
    assert_includes changelog, "authorize_write"
    assert_includes readme, "2.9.2"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-292"
  end

  def test_docs_cover_the_2_9_3_page_nav_spec_block
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    helper = File.read(File.join(ROOT, "app/helpers/recording_studio_admin/page_nav_helper.rb"))
    engine_sources = (
      Dir[File.join(ROOT, "app/views/**/*.erb")] +
      Dir[File.join(ROOT, "app/helpers/**/*.rb")] +
      Dir[File.join(ROOT, "lib/generators/**/*.{rb,erb}")]
    ).map { |path| File.read(path) }.join

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes helper, "flat_pack_page_nav"
    assert_includes helper, "with_back"
    assert_includes helper, "with_close"
    assert_includes helper, "fallback_url"
    refute_includes helper, "anchor_href:"
    refute_includes helper, "anchor_tooltip:"
    refute_includes helper, "back_tooltip:"
    refute_includes helper, "anchor_label:"
    refute_includes engine_sources, "anchor_href:"
    refute_includes engine_sources, "anchor_tooltip:"
    refute_includes engine_sources, "back_tooltip:"
    refute_includes engine_sources, "anchor_label:"
    refute_includes engine_sources, "recording_studio_page_nav("
    engine_sources.scan(/FlatPack::Card::Component\.new\((.*?)\)(?:\s+do|\s*$)/m).each do |args|
      refute_match(/\bstyle:/, args.first, "Card still takes style:")
    end

    assert_includes upgrading, "## Upgrading to 2.9.3"
    assert_includes upgrading, "with_back"
    assert_includes upgrading, "with_close"
    assert_includes upgrading, "recording_studio_admin_page_heading"
    assert_includes changelog, "## 2.9.3"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-293"
    assert_includes changelog, "with_back"
    assert_includes changelog, "with_close"
    assert_includes readme, "2.9.3"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-293"
    assert_includes readme, "with_back"
    assert_includes readme, "with_close"
  end

  def test_docs_cover_the_2_9_1_core_ceiling_and_flatpack_api
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    controller = File.read(
      File.join(ROOT, "app/controllers/recording_studio_admin/application_controller.rb")
    )
    helper = File.read(File.join(ROOT, "app/helpers/recording_studio_admin/page_nav_helper.rb"))
    engine_sources = (
      Dir[File.join(ROOT, "app/views/**/*.erb")] +
      Dir[File.join(ROOT, "app/helpers/**/*.rb")] +
      Dir[File.join(ROOT, "lib/generators/**/*.{rb,erb}")]
    ).map { |path| File.read(path) }.join

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio", ">= 7.0.0", "< 8.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemspec, 'view_component", ">= 4.14", "< 5"'
    assert_includes gemfile, 'gem "recording_studio", "~> 7.8", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                             'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_exportable", "~> 0.8", ' \
                                   'github: "bowerbird-app/RecordingStudio_exportable", tag: "v0.8.1"'
    assert_includes dummy_gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                                   'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes controller, "recording_studio_layout"
    assert_includes controller, "RecordingStudioAdmin.configuration.layout_for(recording_studio_admin_surface)"
    refute_match(/\blayout ["']/, controller)
    assert_includes helper, "flat_pack_page_nav"
    assert_includes helper, "register_page_nav"
    assert_includes helper, "with_back"
    assert_includes helper, "with_close"
    refute_includes helper, "recording_studio_page_nav("
    refute_includes engine_sources, "back_icon:"
    refute_includes engine_sources, "anchor_label:"
    refute_includes engine_sources, "recording_studio_page_nav("
    engine_sources.scan(/FlatPack::Card::Component\.new\((.*?)\)(?:\s+do|\s*$)/m).each do |args|
      refute_match(/\bstyle:/, args.first, "Card still takes style:")
    end

    assert_includes upgrading, "## Upgrading to 2.9.1"
    assert_includes upgrading, ">= 6.3.0, < 7"
    assert_includes upgrading, "v0.24.1"
    assert_includes upgrading, "v0.5.12"
    assert_includes changelog, "## 2.9.1"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-291"
    assert_includes changelog, "GHSA-8qw7-6phv-7q6p"
    assert_includes readme, "2.9.1"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-291"
  end

  def test_docs_cover_the_2_9_0_pins_layout_and_export_source
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    controller = File.read(
      File.join(ROOT, "app/controllers/recording_studio_admin/application_controller.rb")
    )
    screen_request_helpers = [
      File.read(File.join(ROOT, "app/controllers/recording_studio_admin/screen_request_helpers.rb")),
      File.read(File.join(ROOT, "app/controllers/recording_studio_admin/screen_export_helpers.rb")),
      File.read(File.join(ROOT, "app/controllers/recording_studio_admin/screen_export_token_helpers.rb"))
    ].join
    initializer = File.read(
      File.join(ROOT, "lib/generators/recording_studio_admin/install/templates/recording_studio_admin_initializer.rb")
    )
    base_controller = File.read(
      File.join(
        ROOT,
        "lib/generators/recording_studio_admin/admin_root/templates/app/controllers/admin/base_controller.rb"
      )
    )
    home_show = File.read(
      File.join(ROOT, "app/views/recording_studio_admin/home/show.html.erb")
    )

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                             'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                             'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_root_switchable", "~> 0.23", ' \
                                   'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.23.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_cache", "~> 0.11", ' \
                                   'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    refute_includes controller, "trusted_export_sources"
    refute_includes screen_request_helpers, "trusted_export_sources"
    assert_includes screen_request_helpers, 'source: "recording_studio_admin"'
    refute_includes initializer, 'config.layout = "application"'
    assert_includes base_controller, "recording_studio_layout { RecordingStudioAdmin.configuration.layout }"
    refute_includes base_controller, 'layout "admin"'
    refute_includes home_show, "collapse: :menu"

    assert_includes upgrading, "## Upgrading to 2.9.0"
    assert_includes upgrading, "trusted_export_sources"
    assert_includes upgrading, "Add `recording_studio_admin` to `RecordingStudioExportable`"
    assert_includes upgrading, "config.trusted_export_sources"
    assert_includes upgrading, "Admin exports return no token"
    assert_includes changelog, "## 2.9.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-290"
    assert_includes changelog, "app/views/layouts/admin.html.erb"
    refute_includes changelog, "collapse: :menu"
    assert_includes readme, "2.9.0"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-290"
  end

  def test_docs_cover_the_2_8_0_date_range_preset_and_integer_ticks
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes changelog, "## 2.8.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-280"
    assert_includes changelog, ":last_30_days"
    assert_includes changelog, "integer_ticks: true"
    assert_includes upgrading, "## Upgrading to 2.8.0"
    assert_includes upgrading, "v0.1.331"
    assert_includes upgrading, "integer_ticks: true"
    assert_includes readme, "2.8.0"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-280"
  end

  def test_docs_cover_the_2_7_3_housekeeping_patch
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    install_guide = File.read(
      File.join(ROOT, "lib/generators/recording_studio_admin/install/INSTALL.md")
    )

    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes changelog, "## 2.7.3"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-273"
    assert_includes upgrading, "## Upgrading to 2.7.3"
    assert_includes readme, "2.7.3"
    assert_includes gemspec, "https://github.com/bowerbird-app/RecordingStudio_admin"
    assert_includes install_guide, "recording_studio_admin:resource_action"
  end

  def test_upgrading_doc_covers_the_2_7_2_pin_bump
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio", ">= 7.0.0", "< 8.0"'
    refute_includes gemspec, 'recording_studio", "~> 6.3'
    assert_includes gemfile, 'gem "recording_studio", "~> 7.8", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes gemfile, 'gem "recording_studio_accessible", "~> 0.71", ' \
                             'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"'
    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                             'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes gemfile, 'view_component", "~> 4.20"'
    assert_includes dummy_gemfile, 'gem "recording_studio", "~> 7.8", ' \
                                   'github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_root_switchable", "~> 0.23", ' \
                                   'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.23.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_cache", "~> 0.11", ' \
                                   'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    assert_includes dummy_gemfile, 'view_component", "~> 4.20"'
    initializer = File.read(File.join(ROOT, "test/dummy/config/initializers/recording_studio_root_switchable.rb"))
    assert_includes initializer, 'config.layout = "flat_pack_sidebar"'
    refute_includes initializer, ":application_layout"
    refute File.exist?(File.join(ROOT, "test/support/widen_recording_studio_requirement.rb"))
    refute_includes gemfile, "widen_recording_studio_requirement"
    refute_includes dummy_gemfile, "widen_recording_studio_requirement"
    assert_includes gemfile, "require: false"
    assert_includes dummy_gemfile, "require: false"

    assert_includes upgrading, "## Upgrading to 2.7.2"
    assert_includes upgrading, ">= 6.3.0"
    assert_includes upgrading, "v0.11.0"
    assert_includes upgrading, "v0.6.0"
    assert_includes upgrading, "flat_pack_sidebar"
    assert_includes upgrading, "recording_studio_accessible:migrations"
    assert_includes upgrading, "No runtime code change"

    assert_includes changelog, "## 2.7.2"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-272"
    assert_includes changelog, "No runtime code change"

    assert_includes readme, "2.7.2"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-272"
  end

  def test_upgrading_doc_covers_the_2_7_1_compact_widget_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes upgrading, "## Upgrading to 2.7.1"
    assert_includes upgrading, "min-h-28"
    assert_includes upgrading, "plotOptions.radialBar.dataLabels.value.show"
    assert_includes upgrading, "h-[26rem]"
    assert_includes upgrading, "first 5 items"
    assert_includes changelog, "h-[26rem]"
    assert_includes changelog, "first 5 items"
    assert_includes readme, "h-[26rem]"
    assert_includes changelog, "## 2.7.1"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-271"
    assert_includes readme, "2.7.1"
    assert_includes readme, "docs/UPGRADING.md#upgrading-to-271"
  end

  def test_upgrading_doc_covers_the_2_6_2_dev_dummy_pins
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                             'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                                   'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                                   'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'

    assert_includes upgrading, "## Upgrading to 2.6.2"
    assert_includes upgrading, "v0.7.0"
    assert_includes upgrading, "v0.6.1"
    assert_includes upgrading, "No runtime code change"

    assert_includes changelog, "## 2.6.2"
    assert_includes changelog, "v0.7.0"
    assert_includes changelog, "v0.6.1"
    assert_includes changelog, "No runtime code change"
  end

  def test_upgrading_doc_covers_the_2_6_1_logs_ceiling
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))

    assert_includes upgrading, "## Upgrading to 2.6.1"
    assert_includes upgrading, ">= 0.4.1, < 1.0"
    assert_includes upgrading, "CI tested with 0.5.0"
    assert_includes upgrading, "No code change"

    assert_includes changelog, "## 2.6.1"
    assert_includes changelog, ">= 0.4.1, < 1.0"
    assert_includes changelog, "CI tested with 0.5.0"
    assert_includes changelog, "No code change"
  end

  def test_upgrading_doc_covers_the_2_6_0_logs_adoption
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    registration = File.read(File.join(ROOT, "lib/recording_studio_admin/logs_registration.rb"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, '"recording_studio_logs", ">= 0.4.1", "< 2.0"'
    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                                   'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes registration, "partition_interval: nil"
    assert_includes registration, "retention: resolved_retention"
    assert_includes registration, "root_column: :root_recording_id"
    refute_includes registration, "RecordingStudioLogs.aggregate("
    refute_includes registration, "admin/audit_counts"
    refute_includes registration, "actor_type:"
    refute_includes registration, "ip_address:"
    refute_includes registration, "user_agent:"
    refute_includes registration, "request_id:"
    refute_includes registration, "error_class:"
    refute_includes registration, "error_message:"

    assert_includes upgrading, "## Upgrading to 2.6.0"
    assert_includes upgrading, "recording_studio_admin:logs"
    assert_includes upgrading, ":indefinite"
    assert_includes upgrading, "admin_audit_logs"
    assert_includes upgrading, "Cleanup waiting"
    refute_includes upgrading, "logs_summaries_enabled"
    refute_includes upgrading, "admin_audit_day_summaries"

    assert_includes changelog, "## 2.6.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-260"
    assert_includes changelog, "recording_studio_logs"
    assert_includes changelog, "No summary or aggregate tables"
    refute_includes changelog, "logs_summaries_enabled"

    assert_includes readme, "2.6.0"
    assert_includes readme, "There is no summary table"
    refute_includes readme, "logs_summaries_enabled"
    refute_includes readme, "admin/audit_counts"
  end

  def test_upgrading_doc_covers_the_2_5_1_admin_activity_logs_layout
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    screen = File.read(File.join(ROOT, "lib/recording_studio_admin/admin_activity_logs_screen.rb"))
    section = File.read(File.join(ROOT, "lib/recording_studio_admin/admin_activity_logs_section.rb"))

    assert_includes version, 'VERSION = "2.35.0"'
    refute_includes screen, 'widget "widgets.admin_activity_logs.activity_overview"'
    assert_includes screen, "filter_presentation :modal, inline_count: 2"
    assert_includes section, 'widget "widgets.admin_activity_logs.activity_overview"'
    assert_includes section, "style: :secondary"

    assert_includes upgrading, "## Upgrading to 2.5.1"
    assert_includes upgrading, "Admin activity overview"
    assert_includes upgrading, "inline_count: 2"
    assert_includes upgrading, "section, not the screen"

    assert_includes changelog, "## 2.5.1"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-251"
    assert_includes changelog, "inline"

    assert_includes readme, "2.5.1"
    assert_includes readme, "Admin activity overview"
  end

  def test_upgrading_doc_covers_the_2_5_0_date_series_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    support = File.read(File.join(ROOT, "lib/recording_studio_admin/admin_activity_logs_support.rb"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes support, "def date_series(relation, field: :created_at, bucket: :day)"
    assert_includes support, "MAX_DATE_SERIES_BUCKETS = 1_000"

    assert_includes upgrading, "## Upgrading to 2.5.0"
    assert_includes upgrading, "date_series"
    assert_includes upgrading, "empty buckets"
    assert_includes upgrading, "1_000"

    assert_includes changelog, "## 2.5.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-250"
    assert_includes changelog, "date_series"
    assert_includes changelog, "0"

    assert_includes readme, "2.5.0"
    assert_includes readme, "date_series"
  end

  def test_upgrading_doc_covers_the_2_4_0_flatpack_card_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    dummy_gemfile = File.read(File.join(ROOT, "test/dummy/Gemfile"))
    views = Dir[File.join(ROOT, "app/views/**/*.erb")].map { |path| File.read(path) }.join

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'flat_pack", ">= 0.5.10"'
    assert_includes gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes dummy_gemfile, 'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    refute_includes views, "style: :outlined"

    assert_includes upgrading, "## Upgrading to 2.4.0"
    assert_includes upgrading, "border: :strong"
    assert_includes upgrading, 'tag: "v0.1.254"'
    assert_includes upgrading, ":brand_subtle"

    assert_includes changelog, "## 2.4.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-240"
    assert_includes changelog, "v0.1.254"
    assert_includes changelog, "border: :strong"

    assert_includes readme, "2.4.0"
    assert_includes readme, "v0.1.254"
    assert_includes readme, "border: :strong"
    assert_includes readme, "FlatPack `~> 0.1.254`"
    assert_includes readme, "overrides must move to `border: :strong`"
  end

  def test_upgrading_doc_covers_the_2_3_0_trashable_api_release
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))
    version = File.read(File.join(ROOT, "lib/recording_studio_admin/version.rb"))
    gemspec = File.read(File.join(ROOT, "recording_studio_admin.gemspec"))
    gemfile = File.read(File.join(ROOT, "Gemfile"))
    resolver = File.read(File.join(ROOT, "lib/recording_studio_admin/section_recording_resolver.rb"))

    assert_includes version, 'VERSION = "2.35.0"'
    assert_includes gemspec, 'recording_studio_trashable", ">= 0.16.1", "< 2.0"'
    assert_includes gemfile, 'gem "recording_studio_trashable", "~> 1.3", ' \
                             'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"'
    assert_includes gemfile, "require: false"
    assert_includes gemfile, "recording_studio_trashable"
    refute_includes resolver, "recording_studio_trashable_kept_sql"
    refute_includes resolver, "kept_sql_available?"
    assert_includes resolver, "unscoped.kept"

    assert_includes upgrading, "## Upgrading to 2.3.0"
    assert_includes upgrading, "recording_studio_trashable_kept_sql"
    assert_includes upgrading, 'tag: "v0.10.0"'
    assert_includes upgrading, "require: false"
    assert_includes upgrading, "query-only"
    assert_includes upgrading, "same"
    assert_includes upgrading, "`unscoped` base matches main"
    assert_includes upgrading, "recording_studio_metrics"
    assert_includes upgrading, 'tag: "v0.2.0"'

    assert_includes changelog, "## 2.3.0"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-230"
    assert_includes changelog, "recording_studio_trashable"
    assert_includes changelog, "~> 0.10"
    assert_includes changelog, "recording_studio_trashable/query"

    assert_includes readme, "2.3.0"
    assert_includes readme, "RecordingStudio::Recording.kept"
    refute_includes readme, "recording_studio_trashable_active.find_by(recordable: admin_root)"

    assert_includes resolver, "kept_recordings"
    refute_includes resolver, "trashed_at"
    engine = File.read(File.join(ROOT, "lib/recording_studio_admin/engine.rb"))
    assert_includes engine, 'require "recording_studio_trashable/query"'
  end

  def test_upgrading_doc_covers_the_2_0_floor_and_mixin_migration
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))

    assert_includes upgrading, "## Upgrading to 2.0.0"
    assert_includes upgrading, "recording_studio_accessible ~> 0.6"
    assert_includes upgrading, 'tag: "v4.7.0"'
    assert_includes upgrading, 'tag: "v0.18.0"'
    assert_includes upgrading, "RecordingStudio.enable_capability(:accessible, on: self)"
    assert_includes upgrading, "bootstrap_owner_access!"
    assert_includes upgrading, "Keep **AdminRoot owned**"
    assert_includes upgrading, "recording_studio_billing"
    assert_includes upgrading, "recording_studio_webhooks"
    assert_includes upgrading, "Phase 6"
    assert_includes upgrading, "`AllowsAccessibleChildren` and `recording_studio_accessible_children` are gone"

    assert_includes changelog, "### Upgrade Notes"
    assert_includes changelog, "docs/UPGRADING.md"
    assert_includes changelog, "Webhooks tracks this repo untagged"
    assert_includes changelog, "Accessible `0.8`–`0.11` migrations"
  end

  def test_readme_points_hosts_at_upgrade_notes
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes readme, "## Upgrading"
    assert_includes readme, "docs/UPGRADING.md"
    assert_includes readme, "RecordingStudio `v7.17.0` (`~> 7.8`)"
    assert_includes readme, "Accessible `v0.54.1`"
    assert_includes readme, "RecordingStudio `v7.17.0` (`~> 7.8`)"
    assert_includes readme, "Accessible `v0.54.1`"
    assert_includes readme, "Exportable `v0.7.1`"
    assert_includes readme, "Logs `v0.8.2`"
    assert_includes readme, "Trashable `v1.2.3`"
    assert_includes readme, "Metrics `v0.9.2`"
    assert_includes readme, "Flatpack tag `v0.5.42` (`~> 0.5`)"
    assert_includes readme, "Root Switchable `v0.23.0` (`~> 0.23`) with Cache `v0.11.0` (`~> 0.11`)"
    assert_includes readme, "bootstrap_owner_access!"
  end

  def test_docs_cover_cloud_agent_boot_and_the_2_0_2_rebuild
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes upgrading, "## Upgrading to 2.0.2"
    assert_includes upgrading, "Rebuild the Cloud Agent environment with Draft off"
    assert_includes upgrading, "cursor-skills.md"

    assert_includes changelog, "## 2.0.2"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-202"
    assert_includes changelog, "Draft off"

    assert_includes readme, "## Cloud Agent boot"
    assert_includes readme, "docs/cursor-skills.md"
  end

  def test_docs_cover_frame_endpoints_and_the_2_0_1_page_load_redirect
    upgrading = File.read(File.join(ROOT, "docs/UPGRADING.md"))
    changelog = File.read(File.join(ROOT, "CHANGELOG.md"))
    readme = File.read(File.join(ROOT, "README.md"))

    assert_includes upgrading, "## Upgrading to 2.0.1"
    assert_includes upgrading, "Sec-Fetch-Dest: document"
    assert_includes upgrading, "### Verify the upgrade"

    assert_includes changelog, "## 2.0.1"
    assert_includes changelog, "docs/UPGRADING.md#upgrading-to-201"

    assert_includes readme, "### Frame endpoints"
    assert_includes readme, "/admin/screens/:key/table_count"
    assert_includes readme, "`Sec-Fetch-Dest: document`"
  end
end
