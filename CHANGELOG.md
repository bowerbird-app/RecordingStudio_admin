# Changelog

## 2.35.0 - 2026-12-31

### Changed

- Development and dummy Gemfiles pin Recording Studio `v7.17.0` (`~> 7.8`), Flatpack `v0.5.42` (`~> 0.5`), Accessible `v0.71.0` (`~> 0.71`), Logs `v0.10.0` (`~> 0.10`), Metrics `v0.12.0` (`~> 0.12`), Orderable `v0.13.0` (`~> 0.12`), and Trashable `v1.4.0` (`~> 1.3`). The dummy also pins Exportable `v0.8.1` (`~> 0.8`), Root Switchable `v0.23.0` (`~> 0.23`), and Cache `v0.11.0` (`~> 0.11`). `view_component` stays `~> 4.20`. Gemspec ranges are unchanged, so runtime dependency floors do not change. These pins are development and test dependencies.
- Security: lockfile-only dependency updates (root: `action_text-trix` 2.1.19 → 2.1.21, `crass` 1.0.8 → 1.0.10, `nokogiri` 1.19.7 → 1.20.0, `puma` 8.0.3 → 8.2.1, `rack` 3.2.8 → 3.2.9, `rdoc` 8.1.0 → 8.2.0, `simplecov` 1.1.1 → 1.3.3, `websocket-driver` 0.9.0 → 0.9.2; dummy: `bootsnap` 1.25.0 → 1.27.1, `kamal` 2.12.0 → 2.13.0, `nokogiri` 1.19.7 → 1.20.0, `puma` 8.0.4 → 8.2.1, `rdoc` 8.1.0 → 8.2.0, `simplecov` 1.3.2 → 1.3.3).

### Upgrade notes

- No host action is required. Gemspec floors stay the same. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2350).

## 2.34.1 - 2026-12-22

### Changed

- The Actor column on the Admin activity logs screen shows the actor's name or email when the actor record is still present. It batch-loads the current page of actors. Missing actors, unknown types, and incompatible ids still fall back to `Type #id`.

### Upgrade notes

- No host action is required unless you copied the Admin activity logs screen. A copied screen keeps `User #<id>` until it uses the gem Actor column. `actor_label` still accepts a log with no context. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2341).

## 2.34.0 - 2026-12-22

### Added

- `RecordingStudioAdmin.screen_path` and `RecordingStudioAdmin.section_path` build admin screen and section paths without a request, controller, or `Context`. They return `nil` when Admin is not mounted, or when the key is blank or unregistered.

### Upgrade notes

- No host action is required. Jobs and sibling gems can call the new helpers instead of hardcoding `/admin/screens/...`. `Context#admin_screen_path` and `Context#admin_section_path` stay the same. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2340).

## 2.33.1 - 2026-12-22

### Changed

- The **Menu** button on `GET /admin` opens `/admin/menu` in a navigable FlatPack modal (`id: "admin-menu"`). It no longer navigates to the full-page menu.

### Upgrade notes

- No host action is needed unless you copied `home/show`. A copied home keeps the Menu link until that copy opens the navigable modal. `GET /admin/menu` and `GET /admin/sections` stay full pages. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2331).

## 2.33.0 - 2026-12-22

### Added

- `GET /admin` is an admin home of saved widgets. Widgets load in a three-column grid, compact widgets first. Manage widgets opens a two-step dialog to add, reorder, and remove them. Order is stored with Recording Studio Orderable on the admin root. Each saved row keeps the widget usage, including variant and params.

### Changed

- The searchable admin menu moves to `GET /admin/menu`. `GET /admin/sections` still opens that menu. Menu modals use `src: "/admin/menu"`. Menu stays in the top nav. Manage widgets sits in the overflow menu for people who can edit the admin root.

### Upgrade notes

- Add `AdminHomeWidget`, turn Ordering on for the admin root, and run the Orderable and Trashable migrations. Point menu modals at `/admin/menu`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2330).

## 2.32.0 - 2026-12-21

### Added

- The admin menu at `GET /admin` and `GET /admin/sections` can open inside a Flatpack modal. A navigable modal (`navigable: true`, `src: "/admin"`) receives `FlatPack::Modal::Screen` when the request asks for Turbo-Frame `<id>-screen`. A plain `<turbo-frame id="admin-home" target="_top">` still extracts the same menu.

### Changed

- Menu rows set `data-turbo-frame="_top"`, so choosing one leaves the modal and opens the full page. Search submits into the frame that is open. Typing inside a dialog does not rewrite the host page URL.

### Upgrade notes

- No host action is required to keep the full-page menu. Mount `FlatPack::Modal::Component` as in the README to open the menu in a modal. Use `align: :start`, `body_height_mode: :fixed`, and `body_height: "min(65vh, 36rem)"` so the dialog stays put while the list filters. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2320).

## 2.31.0 - 2026-12-21

### Added

- Host and addon controllers can render a registered `RecordingStudioAdmin::Screen` on their own URL with `RecordingStudioAdmin::InlineScreen` and `render_recording_studio_admin_screen`. Turbo frames (`screen-filters`, `screen-chart`, `screen-table`, `screen-table-count`) stay on `request.path`. The host keeps its layout, title, and page nav. The host authenticates the actor. Admin still authorizes Accessible on the host-supplied recording. Section enablement is not required.

### Changed

- Screen templates look up nested partials with `recording_studio_admin/screens/...` so they render from a host controller.

### Upgrade notes

- Include `RecordingStudioAdmin::InlineScreen` on the host action, call `return if recording_studio_admin_inline_screen(...)`, and render `render_recording_studio_admin_screen(@screen)` in the host template. A copied `screens/show` that still uses relative partials works only from `ScreensController`. Point those copies at `recording_studio_admin/screens/...`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2310).

## 2.30.0 - 2026-12-18

### Changed

- The admin screen filter bar uses `FlatPack::OverflowRow::Component`. Inline filters and the Filters button stay on one row. The row scrolls sideways, hides the scrollbar, and fades the trailing edge when more is off-screen. Inline fields use `min-w-48` below the `md` breakpoint and `md:min-w-64` from there up.

### Upgrade notes

- No host action is needed. A copied `screens/_filters` keeps wrapping until it uses `FlatPack::OverflowRow::Component`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2300).

## 2.29.0 - 2026-12-18

### Changed

- Screen widgets render in `FlatPack::Carousel::Component` (`side_preview: true` when the row has more than one widget, `bleed: true`, 1 / 2 / 3 per view). Compact widgets and card widgets stay in separate rows. Indicators and the counter stay off. Previous and next show when a row has more than three widgets. Async screen frames stretch to the slide. Section pages still use the grid.

### Upgrade notes

- A copied `screens/show` keeps the three-column grid until it uses the carousel. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2290).

## 2.28.0 - 2026-12-17

### Changed

- The admin home type filter is a dropdown in the search field. `FlatPack::Search::Component` renders it with `with_trailing`. The separate All, Sections, Screens, and Links buttons are gone.
- Gemspec `flat_pack` is `>= 0.5.10`. Development and dummy Gemfiles pin tag `v0.5.10`.

### Upgrade notes

- Hosts need Flatpack `>= 0.5.10`. A copied `home/show` keeps the type buttons until it uses the trailing select. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2280).

## 2.27.1 - 2026-12-17

### Fixed

- Page nav action buttons use `size: :md` for primary, secondary, and destructive.

### Changed

- Development and dummy Gemfiles pin Flatpack tag `v0.3.8`. The gemspec stays `>= 0.2.4`.

### Upgrade notes

- No host action is needed. A copied `shared/_page_nav` keeps `:sm` until that copy uses `:md`. Recording Studio's default layout still draws these buttons at `:sm`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2271).

## 2.27.0 - 2026-12-17

### Added

- The admin home search filters the sections, screens, and links already on the page. Typing updates the address bar and does not request the server.

### Upgrade notes

- No host action is needed. `?q=` and `type=` still filter on the server. A copied `home/show` keeps submitting on each keystroke until it matches the gem view. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2270).

## 2.26.0 - 2026-12-15

### Added

- `column:` on a `:within` filter. It defaults to `:id`. Set `column: :recording_id` when the screen rows are not recordings. The ids still come from the within catalog. An unknown id or an id outside that catalog is ignored.

### Upgrade notes

- Pass `column: :recording_id` instead of prepending `WithinFilter` when a screen matches a recording id stored on another column. Recording Studio Downloadable can replace its `WithinLogFilter` prepend with that option. Screens that omit `column:` still match `id`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2260).

## 2.25.1 - 2026-12-01

### Fixed

- Clicking a section, screen, or registered link on the admin home opens that page. The `admin-home` frame uses `target="_top"`. Search and the type filters still target `admin-home`.

### Upgrade notes

- A copied `home/show` keeps those links inside `admin-home` until the frame sets `target: "_top"`. Search and the type filters already set `data-turbo-frame="admin-home"`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2251).

## 2.25.0 - 2026-11-30

### Added

- A section can set `access_avatars false`. The section page then skips Accessible avatars and + Access. The default is true, so other sections keep both.
- `skip_if:` on a screen filter. The lambda receives the screen context. `filter_value` is the normalized value of any filter on that screen, so the lambda can see that another filter is on. A true result leaves this filter out of the table, the summary, the previous-period comparison, and async widget frames. The control still renders. Every filter type accepts it.

### Changed

- A screen widget renders with its declared `view_variant`. Omit it and the widget stays compact. `:card` renders the full card, in its own grid beside the compact widgets.
- The async widget frame sends `widget_render_variant` as `card` or `compact`. `ScreenWidgetsController` accepts both. Any other value renders compact.

### Upgrade notes

- Declare `view_variant: :card` on a screen widget that should render as a full card. A copied `screens/show` that still passes `variant: :compact` keeps every widget compact. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2250).
- Set `access_avatars false` on the section that should hide them. A copied `sections/show` still renders them until it checks `@section.access_avatars`. A helper prepend that blanks avatars on every admin section can be deleted. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2250).
- Pass `skip_if:` instead of prepending `DateRangeFilter#apply`. `:last_4_weeks` already covers today and the previous 27 days. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2250).

## 2.24.0 - 2026-11-30

### Changed

- Screen count charts pass `compact_ticks: true` to `FlatPack::Chart::Component`. A count chart is one that already uses whole-number ticks. Value-axis labels and tooltips use the compact form (`2.4K`, `1.2M`). Charts that are not counts stay the same.
- A count axis picks the smallest whole step from 1, 2, 2.5, or 5 times a power of ten, and a tick count from 4 to 6, so the max is the tightest nice ceiling at or above the peak. A peak of 2,409 ends at 3,000. A peak of 40 ends at 50. Zero or empty data stays on a small 0–4 axis.
- Gemspec Flatpack is `>= 0.2.4`. Development and dummy pins use tag `v0.2.4`.

### Upgrade notes

- Hosts need Flatpack `>= 0.2.4`. A copied screen chart partial needs `compact_ticks:` to show compact labels. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2240).

## 2.23.0 - 2026-11-30

### Added

- `RecordingStudioAdmin.register_link` registers a shortcut for the admin home and for `available_admin_items`. Re-registering a key replaces the link. Pass `include: %i[sections screens links]` to search links next to sections and screens.

### Changed

- `GET /admin` renders `HomeController#show`, titled Admin home. `GET /admin/sections` renders the same page. With no query the page lists registered links, then sections, in one list. A query hides that browse list and ranks matching sections, screens, and links in one list. Each row has a type badge. The type filter includes Links. A link `group` is searchable and is not a heading.
- Home copy lives under `recording_studio.admin.home`.

### Upgrade notes

- `visible_if` hides a link. It does not protect the page the path opens. Move locale overrides from `recording_studio.admin.sections.index` to `recording_studio.admin.home`. A copied `sections/index` view is unused. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2230).

## 2.22.0 - 2026-11-30

### Added

- Widget `metadata[:unit_prefix]` (symbol or string key) prefixes a numeric metric. Compact `3432.5` with `$` shows as `$3.4K`, and the tooltip shows `$3,432.5`. A negative value puts the sign before the prefix (`-$3.4K`). A string value ignores the prefix. Numbers under 1,000 stay full (`$12`). The prefix can sit beside `unit_label`.

### Changed

- A full-size widget shows the prefix on the value. `unit_label` is small muted Flatpack Text beside the value, including when no prefix is set.

### Upgrade notes

- Set `metadata[:unit_prefix]` to prefix numeric metrics. A copied `_widget` partial needs the same update to show the prefix and the full-size unit text. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2220).

## 2.21.1 - 2026-11-30

### Changed

- A full widget link is an icon-only ghost button (`arrow-up-right`, `size: :xs`) instead of a secondary "More" button. The tooltip and the accessible name stay `Open %{label}`.

### Upgrade notes

- A copied `_widget` partial still shows "More" until it is updated. `recording_studio.admin.widgets.more` is no longer rendered. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2211).

## 2.21.0 - 2026-11-30

### Changed

- `GET /admin` renders the sections search page (`SectionsController#index`). `GET /admin/sections` still renders that page. A section is `GET /admin/sections/:key`.
- Page nav back and close still follow the anchor. A missing anchor falls back to the mount path, which is the search page.

### Removed

- `root_section` and `root_section_key` on a surface. `Context#root_admin_section_key` is gone. `SectionsController#show` uses `params[:key]` only.

### Upgrade notes

- Delete `root_section` from `recording_studio_admin_for` and from `config.surface`. The section that used to open at the mount root stays at `/sections/:key` and is listed on the search page. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2210).

## 2.20.1 - 2026-11-30

### Changed

- The admin sections index uses Flatpack Heading for search group headings and Flatpack Text for item subtitles, the empty search message, and the empty section list message. Search, filters, and i18n keys stay the same.
- Dummy lockfile `puma` is `8.0.4` (was `8.0.3`) and `net-ssh` is `7.3.10` (was `7.3.8`) so Bundler Audit is clean for the current puma and net-ssh advisories. Dummy `brakeman` is `8.1.1` so `bin/brakeman --ensure-latest` matches the current release. Dummy `.ruby-version` is `3.3.14` so Brakeman's Ruby2Shell check stays quiet.

### Upgrade notes

- A copied `recording_studio_admin/sections/index` view keeps its own markup. The engine view follows Flatpack type for those lines. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2201).

## 2.20.0 - 2026-11-19

### Changed

- Development and dummy Gemfiles pin Recording Studio `v7.8.0` (`~> 7.8`), Flatpack `v0.2.0` (`~> 0.2`), Accessible `v0.58.0` (`~> 0.58`), Logs `v0.9.0` (`~> 0.9`), Metrics `v0.10.0` (`~> 0.10`), and Trashable `v1.3.0` (`~> 1.3`). The dummy also pins Exportable `v0.8.0` (`~> 0.8`), Root Switchable `v0.17.0` (`~> 0.17`), and Cache `v0.8.0` (`~> 0.8`). `view_component` stays `~> 4.20`. Gemspec ranges are unchanged.

### Upgrade notes

- Host apps MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not. Gemspec floors stay the same. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2200).
- flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.

## 2.19.1 - 2026-11-18

### Changed

- Development and dummy Gemfiles pin Recording Studio `v7.7.2`, Flatpack `v0.1.379`, Accessible `v0.54.1`, Logs `v0.8.2`, Metrics `v0.9.2`, and Trashable `v1.2.3`. The dummy also pins Exportable `v0.7.1`, Root Switchable `v0.16.1`, and Cache `v0.7.1`. `view_component` is `~> 4.20`. Dummy `simplecov` is `~> 1.1`. Gemspec ranges are unchanged.

### Upgrade notes

- Host apps MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations. Gemspec floors stay the same. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2191).

## 2.19.0 - 2026-11-17

### Added

- Select filters accept `default:`. A missing param uses that default as a string when it is an allowed value, or when the filter has no allow list. A blank param, including All, still means all. An unknown or blank default is ignored. Filters that omit `default:` are unchanged.

### Upgrade notes

- Pass `default:` on a select filter to preselect a value. A copied `_filter_fields` partial is not required. A host prepend on `SelectFilter#normalize` that applied a default can be deleted. This is an additive feat, not feat!. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2190).

## 2.18.0 - 2026-11-16

### Changed

- Runtime Recording Studio dependency caps allow the next major. Core is `>= 7.0.0, < 8.0`. Accessible is `>= 0.43.1, < 2.0`. Logs is `>= 0.4.1, < 2.0`. Trashable is `>= 0.16.1, < 2.0`.

### Upgrade notes

- Hosts can resolve Recording Studio 0.x and 1.x addons up to the next major below 2.0. Core still stops before 8.0. Floors are unchanged. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2180).

## 2.17.0 - 2026-11-16

### Fixed

- Admin audit metadata masks attributes matched by `Rails.application.config.filter_parameters` and `config.audit_filtered_attributes`. A filtered change stays in `changes` with both values set to `[FILTERED]`. Caller-supplied metadata is filtered the same way. The notification, the auditor, and an optional Recording Studio event receive the masked values.
- `UrlSafety.safe_href` rejects a relative or external href that contains a backslash, an ASCII control character, or whitespace. `ApplicationController#preserve_anchor_url` returns `#` when the URL cannot be parsed.

### Changed

- `RecordingStudioAdmin::ApplicationController` calls `protect_from_forgery with: :exception`.

### Upgrade notes

- Filtered audit values are stored as `[FILTERED]`. Add extra names with `config.audit_filtered_attributes`. A request that posts to the admin engine from outside a form needs the CSRF token. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2170).

## 2.16.0 - 2026-11-15

### Changed

- Recording Studio is `>= 7.0, < 8.0`. `RecordingStudio.root_recording_for` only finds a root. A missing root is `nil`.
- A backed section with `parent:` finds that root, then calls `RecordingStudio.create_root_recording!(parent, actor:)` when it is missing. A missing `parent` or `parent_recording` fails closed. Admin screens still require an authorized actor.
- The generated admin root controller finds the admin root recording, then creates it with `create_root_recording!` when it is missing and an actor is present.
- The gemspec requires Accessible `>= 0.43.1, < 1.0` and Trashable `>= 0.16.1, < 1.0`. Development and dummy Gemfiles pin core `v7.0.0`, Accessible `v0.43.1`, Trashable `v0.16.1`, Logs `v0.7.5`, and Metrics `v0.8.0`. The dummy also pins Root Switchable `v0.15.1`, Cache `v0.6.3`, and Exportable `v0.6.1`.

### Upgrade notes

- Seeds, setup, and request paths that created a root by looking it up call `create_root_recording!` with an actor. `config.authorize_write` must allow that create when `root_recording` is nil. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2160).

## 2.15.0 - 2026-11-14

### Changed

- Site-wide screens (`blast_radius :site`) resolve when the current access recording is `RecordingStudioAccessible.admin_root(context:)` and `RecordingStudioAccessible.admin?` allows the actor. The role is `config.required_access_role` (default `:view`). A missing admin root or a denied actor fails closed.
- The gemspec requires Accessible `>= 0.43.0, < 1`. Development and dummy Gemfiles pin Accessible `v0.43.0`.

### Removed

- `config.site_admin_recording_resolver`. Name the admin root with `RecordingStudioAccessible.configuration.admin_root_resolver`.

### Upgrade notes

- Set `admin_root_resolver` on Accessible. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2150).

## 2.14.0 - 2026-11-14

### Changed

- Kept recording queries use `RecordingStudio::Recording.kept`. Section lookup uses `unscoped.kept`. A scoped subtree drops a trashed row, and a kept row under a trashed ancestor, with that same scope.
- The gemspec requires Recording Studio `>= 6.14.0, < 7`, Trashable `>= 0.16.0, < 1`, and Accessible `>= 0.42.0, < 1`. Development and dummy pins are core `v6.14.0`, Trashable `v0.16.0`, and Accessible `v0.42.0`.

### Removed

- Calls to `recording_studio_trashable_kept_sql`, and the `trashed_at` column check in `SectionRecordingResolver`. There is no `trashed_at: nil` fallback.

### Upgrade notes

- Copy `Recording.kept.find_by(...)` into host resolvers that still call `recording_studio_trashable_kept_sql`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2140).

## 2.13.1 - 2026-11-14

### Fixed

- A destructive row action or resource action asks "Are you sure?" when `confirm:` is blank. A delete with no `destructive:` value is destructive. An explicit `confirm:` is kept. An action that is not destructive stays silent.

### Upgrade notes

- Delete buttons and other destructive actions that omitted `confirm:` now prompt before they submit. Pass `confirm:` to use your own words. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2131).

## 2.13.0 - 2026-11-12

### Added

- Select filters accept `blank_label:` for the empty option and the placeholder when no other placeholder is set. `humanize_options: false` keeps option labels as written. Default labels stay humanized.

### Upgrade notes

- This release is an additive feat, not feat!. Screens that omit both options render as they did in `2.12.1`. Pass `blank_label:` and `humanize_options: false` on a select filter instead of copying `_filter_fields`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2130).

## 2.12.1 - 2026-11-12

### Changed

- Charts hide the background grid. Line, area, column, bar, pie, donut, radar, and gauge charts set `grid.show` to false on screen charts, full widget charts, and compact charts. Horizontal bar charts already hid the grid in 2.12.0. Geo charts are unchanged.

### Upgrade notes

- To draw the grid again, set `chart_options: { grid: { show: true } }` on a widget. A screen chart uses `options { { grid: { show: true } } }`. Host options are deep-merged last, so they win. Method signatures are unchanged. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2121).

## 2.12.0 - 2026-11-12

### Added

- `scopeable recordable_types:` declares the recordable types a screen may list under the current access recording.
- `context.scoped_recordings` and `context.scoped_recording_ids` return that recording plus its kept descendants. `context.scoped_screen_path` builds a link to an existing screen.
- Filter type `:within` picks one named item and lists that item plus everything under it. `all_label:` and `name:` set the All text and the item label. `config.within_search_threshold` defaults to 20. Above that, options load from `GET screens/:key/filters/:filter_key/options`.
- Filter `label:` accepts a string, an i18n key, or a callable. The field label and the search placeholder use it. Without a label, the filter key is still humanized.
- `config.max_scoped_recordings` defaults to `5_000`. A larger descendant set raises `ScopeLimitExceeded`. The screen and the within search respond with 422.

### Changed

- `scope` stays the Root Switchable param. A `:within` param of `scope` or `reach` is rejected. Blank and unknown item ids are ignored. A `:recordable_type` filter accepts only types from the screen allowlist. Unknown values are ignored.
- Subtree results leave out a kept recording when a trashed ancestor sits between it and the access recording.
- Horizontal bar charts put the integer count scale on `xaxis`, with `forceNiceScale: false`, and draw the bars without a grow animation, so a count of N ends on N. Their background grid is hidden. Column, line, and area charts keep theirs.
- A horizontal bar date chart with more than 12 rows groups those rows into weeks, then months, then years. `DateAxisLabels` labels the buckets. The count axis stays on `xaxis`. The category axis uses that same step size, because FlatPack integer ticks would otherwise clamp the scale. Column, line, and area charts keep one row per given point.

### Upgrade notes

- Screens that do not call `scopeable` behave as before. This release is an additive feat, not feat!. Hosts that copied `filter :scope` or a reach query from this unreleased version delete them. There is no deprecation shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2120).

## 2.11.0 - 2026-11-11

### Added

- `RecordingStudioAdmin::DateAxisLabels.call` labels a whole chart date series. It returns one string per time, in the same order. Formats live under `recording_studio.admin.date_axis` in `config/locales/en.yml`.

### Changed

- Activity log date series, dummy admin `date_series`, and `distinct_date_series` use `DateAxisLabels`. Week axis labels read `Jun 1`. The first month in 2026 reads `Jan 2026`, and later months in that year stay `Feb`. A single hour at 2025-06-15 10:00 reads `Jun 15 10am`.
- Full category charts use a category x axis and keep labels horizontal. Short axes hide overlapping ticks. Hour axes label round hours and repeat the day on the first visible tick of each day, as in `Nov 7 12am`, `12pm`, `Nov 8 12am`. The value axis uses about five ticks, and its max sits one step above the highest count so a flat series is drawn inside the plot. A repeated label such as a later `3pm` stays visible and is plotted as its own category.

### Upgrade notes

- Exact label strings in host and consumer tests may need updating. RecordingStudio_publications and Metrics screens are two consumers. Method signatures are unchanged. This release is an additive feat, not feat!. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2110).

## 2.10.0 - 2026-11-09

### Added

- `FilterDefinition#allowed_values` passes the request `RecordingStudioAdmin::Context` into positional one-arg `values` / `options` callables, matching table, chart, and totals. Positional zero-arg callables stay unchanged. Other arities unchanged. Hosts can scope dropdown options with `context.controller.current_root_recording` so they match the table.

### Upgrade notes

- Bump the host gem to `2.10.0`. Existing positional `options: -> { ... }` filters keep working. Optional: change a callable to positional `->(context) { ... }` when options should follow the request actor or root. Other arities unchanged. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2100).

## 2.9.3 - 2026-11-06

### Changed

- `recording_studio_admin_page_heading` uses the FlatPack `v0.1.341` Page Nav spec block: `with_back(tooltip:)` for history back (with `fallback_url:` when an anchor is present) and `with_close(href:, tooltip:)` when that anchor is present. It no longer passes `anchor_href:`, `anchor_tooltip:`, or `back_tooltip:` as arrangement kwargs. Generated admin root and resource form views call that helper instead of those kwargs.
- Engine and generated cards stay on `border:` / `hover:` / `background:`, not Card `style:`. Button and Alert still take `style:`.

### Upgrade notes

- Bump the host gem to `2.9.3`. Drop host helper prepends and copied engine views that existed to keep Close. Call `recording_studio_admin_page_heading` or `flat_pack_page_nav` with `with_back` / `with_close`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-293).

## 2.9.2 - 2026-11-05

### Changed

- Section child writes and admin action audit `record!` calls pass an explicit `actor:` from the admin context. They no longer rely on `Current.actor` through `config.actor`.
- Dummy `RecordingStudio.configure` sets a real `config.authorize_write` (Accessible `:edit` on the root, not `actor.present?`). Hosts must set an authorizer before Recording Studio core `6.5.0`, where missing `authorize_write` raises `AuthorizationError` and a missing actor raises `ActorRequired`.

### Upgrade notes

- Bump the host gem to `2.9.2`. Set `RecordingStudio` `config.authorize_write` and pass `actor:` on writes (or keep `config.actor` populated). Do not use `allow_unauthorized_writes` unless you are deliberately keeping open writes. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-292).

## 2.9.1 - 2026-11-04

### Changed

- Gemspec Recording Studio is `>= 6.3.0, < 7`. Development and dummy pins stay core `v6.3.0` and FlatPack `v0.1.341`. Accessible is `v0.24.1`. Dummy Exportable is `v0.5.12`. `view_component` stays `4.20.0` (`>= 4.14`, `< 5`) so GHSA-8qw7-6phv-7q6p stays closed.
- Engine screens still use `recording_studio_layout { configuration.layout_for(surface) }`. Nil falls through to core's Default Layout. Generated `Admin::BaseController` still uses `recording_studio_layout { RecordingStudioAdmin.configuration.layout }`. Dummy views are unchanged.
- Engine views and helpers keep the FlatPack `v0.1.341` Page Nav API: `flat_pack_page_nav` plus `register_page_nav`. They do not pass removed kwargs `back_icon` or `anchor_label`. Cards use `border:` / `variant:`, not `style:`. Button and Badge still take `style:` on that FlatPack tag.

### Upgrade notes

- Bump the host gem to `2.9.1`. Match the development pins if you use those GitHub tags. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-291).

## 2.9.0 - 2026-11-04

### Changed

- Development and dummy pins: Logs `v0.7.3`, Metrics `v0.7.2`, Trashable `v0.12.2`. Dummy-only Root Switchable `v0.11.4` and Cache `v0.6.2`. `view_component` stays `4.20.0`.
- The install generator leaves `config.layout` unset so Recording Studio core's Default Layout applies. The admin root generator still generates `app/views/layouts/admin.html.erb`, but generated `Admin::BaseController` no longer uses it (`recording_studio_layout { RecordingStudioAdmin.configuration.layout }`). Unset `config.layout` falls through to core's Default Layout. The generator itself is unchanged in this release.
- Admin issues export tokens with `source: "recording_studio_admin"` and no longer writes that source into `RecordingStudioExportable.configuration.trusted_export_sources`. Hosts must list `recording_studio_admin` in that allowlist or Admin exports return no token.
- GitHub Actions Security workflow: Bundler Audit, Brakeman, and Importmap Audit on the dummy app.
- Dummy lockfile `net-ssh` is `7.3.8` (was `7.3.3`) so Bundler Audit is clean for the net-ssh GHSAs. Dummy `brakeman` is `8.1.0` so `bin/brakeman --ensure-latest` matches the current release.
- Dummy `AdminScreens::Base.distinct_date_series` counts distinct columns with Arel instead of interpolating the column name into `Arel.sql`.
### Upgrade notes

- Bump the host gem to `2.9.0`. Add `recording_studio_admin` to Exportable `config.trusted_export_sources`. Match the development pins if you use those GitHub tags. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-290).

## 2.8.2 - 2026-11-03

### Changed

- Date range filters pass FlatPack `preset_name:` so Apply writes the preset key. Admin no longer owns a sibling hidden preset field or a click handler on Apply. FlatPack 0.1.341 Apply dispatches bubbling `change` on each hidden field it writes, then `flat-pack--flatpack-date-picker:apply`. The existing `change->flat-pack--auto-submit#queueSubmit` path is the only submit. Preset `label:` values still go through `recording_studio.admin.screens.filters.date_presets`.
- Gemspec FlatPack is `>= 0.1.341`. Development and dummy Gemfiles pin tag `v0.1.341`.
- Dummy app bundles `recording_studio_exportable` at tag `v0.5.11`. That release requires Accessible `~> 0.24`, so the development and dummy Accessible pins move from `v0.23.1` to `v0.24.0`. `view_component` stays `4.20.0`.
- Hosts on RecordingStudio_exportable `>= 0.5.11` must set `config.current_actor`. The export engine does not inherit the host `Current.actor` before_action. Without the setting, the export POST returns 403. See [docs/UPGRADING.md](docs/UPGRADING.md#recordingstudio-exportable-0511).

### Upgrade notes

- Bump the host gem to `2.8.2`. Pin FlatPack `>= 0.1.341` (development tag `v0.1.341`). Reload kit JavaScript. Do not keep a host click hook on `[data-flat-pack-date-picker-command='apply']`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-282).

## 2.8.1 - 2026-11-02

### Changed

- `Period.from_preset_key(:last_4_weeks)` uses a 27-day lookback so the range matches Flatpack's "Last 4 weeks" label. Other `last_N_weeks` presets still use seven-day jumps. `Period.from_duration(4.weeks)` is still 28 days back, while the `:last_4_weeks` preset is 27 days back.
- Hosts can set `config.current_root_recording_resolver` (or the same attribute on a surface) to a callable invoked as `call(context)`. That return value is the root used for the admin root check, including `nil`. When the setting is unset, `current_root_recording` stays public and falls through to an ancestor method, then RootSwitchable.

### Upgrade notes

- Bump the host gem to `2.8.1`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-281).

## 2.8.0 - 2026-10-30

### Added

- Date range filters include FlatPack's `:last_30_days` preset at the top of the default picker list, so a last-30-days default shows as that preset instead of a raw from–to string.
- Charts of type line, column, bar, stacked, area, or radar pass `integer_ticks: true` when every plotted y-value is an Integer. Set `integer_ticks: false` in chart options to opt out.

### Upgrade notes

- Bump the host gem to `2.8.0`. Gemspec FlatPack is `>= 0.1.331`. Development and dummy Gemfiles pin Flatpack tag `v0.1.331`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-280).

## 2.7.3 - 2026-10-28

### Changed

- Stop tracking SimpleCov output under `coverage/` and `test/dummy/coverage/`. `coverage/` is gitignored.
- Remove the dummy app's nested GitHub Actions workflow.
- CI Postgres and `DATABASE_URL` use `recording_studio_admin_test`, matching the Rakefile.
- Delete `test/rename_verification_test.rb` (it still asserted version `1.0.1`).
- Delete leftover gem-template docs under `docs/gem_template/` and Copilot agents under `.github/agents/`.
- Codespaces setup script points at `/admin` instead of `/gem_template`.
- Gemspec homepage, source, and changelog URLs use `https://github.com/bowerbird-app/RecordingStudio_admin`.
- CSV export still needs `recording_studio_exportable`; this release does not add that gem. Dummy export tests stay skipped unless that engine is loaded.

### Upgrade notes

- Bump the host gem to `2.7.3`. Development pins stay as in `2.7.2`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-273).

## 2.7.2 - 2026-10-28

### Changed

- Development and dummy Gemfiles pin RecordingStudio `v6.3.0`, Flatpack `v0.1.328`, Accessible `v0.23.1`, Logs `v0.7.1`, Metrics `v0.7.0`, Trashable `v0.12.0`, and `view_component` `4.20.0`. Dummy root switchable is `v0.11.0` with Cache `v0.6.0`. Gemspec `recording_studio` is `>= 6.3.0` with no minor ceiling. Dummy root switchable layout is `"flat_pack_sidebar"`. Dummy copies Accessible 0.23.1 access-request migrations. No engine runtime code change.

### Upgrade notes

- Bump the host gem to `2.7.2` and match the development pins. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-272).

## 2.7.1 - 2026-10-27

### Fixed

- Compact widgets stack the title above the metric. The mini chart sits in a fixed 104px box with `overflow-hidden`, so a gauge percent and a bar no longer paint over the title.
- Compact gauge charts hide the arc's center value. The metric already shows that number.
- Compact cards use `min-h-28` and grow with the title instead of clipping at `max-h-28`.
- A line or area chart with a single point draws a marker. Apex does not stroke a path through one point, so the chart no longer looks empty.
- Dummy Tailwind `@source` entries for this engine are directories, including `lib` and `app/javascript`. The install generator points at those directories too.
- Full widget cards share a fixed `h-[26rem]` height. Charts inside them are 200px tall. A full list shows the first 5 items.

### Upgrade notes

- Rebuild Tailwind after bumping. If you added the install-generator `@source` lines by hand, point them at `recording_studio_admin` `app/views`, `app/helpers`, `app/javascript`, and `lib` directories.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-271).

## 2.7.0 - 2026-10-27

### Changed

- Requires RecordingStudio `>= 6.1.0` and Flatpack `>= 0.1.315`. Development and dummy Gemfiles pin RecordingStudio tag `v6.1.0` and Flatpack commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56` (`0.1.319`). `view_component` is `>= 4.14, < 5` (`4.19.0`).
- Accessible pin is `v0.21.0`. Trashable pin is `v0.12.0`. Logs stays `v0.7.0`. Metrics stays `v0.6.1`. Dummy root switchable stays `v0.8.0`.
- `config.engine_layout` and `surface.engine_layout` are `config.layout` and `surface.layout`.
- Layout resolution is the surface value when it is not `nil`, then the gem `layout`, then `RecordingStudio.configuration.layout`, then `"recording_studio/default_layout"`. `false` skips the layout. A callable must be `call(controller:)`.
- Engine controllers use `recording_studio_layout`. Section and screen headings are `content_for :title` and `:subtitle`. Back and close use `flat_pack_page_nav`. Actions use `register_page_nav`. Avatars use `recording_studio_page_nav_right`.
- The dummy Tailwind sheet no longer re-declares `--color-fp-*` or `@theme inline`. `tailwindcss:build` links the installed FlatPack, Recording Studio, Accessible, and root switchable gems into `app/assets/tailwind/gem_sources` and scans their components, helpers, and views. The install generator no longer injects the theme bridge.

### Upgrade notes

- Rename `engine_layout` to `layout`. Replace `RecordingStudio::UsesDefaultLayout` with `recording_studio_layout`.
- Move page headings out of the view body when the page uses the default layout. Register actions with `register_page_nav`.
- Load the three Flatpack stylesheets before Tailwind.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-270).

## 2.6.2 - 2026-10-22

### Changed

- Development and dummy Gemfiles pin `recording_studio_logs` to GitHub tag `v0.7.0` and `recording_studio_metrics` to `v0.6.1`. No runtime code change.

## 2.6.1 - 2026-10-22

### Changed

- `recording_studio_logs` `>= 0.4.1, < 1.0` (CI tested with 0.5.0). No code change.

## 2.6.0 - 2026-10-21

### Added

- `recording_studio_logs` (`>= 0.4.1, < 0.6`). Development and dummy Gemfiles pin GitHub tag `v0.5.0`.
- RecordingStudioLogs registration for the host `admin_audit_logs` table (`partition_interval: nil`, `root_column: :root_recording_id`, retention `:indefinite`). No summary or aggregate tables.
- `root_recording_id` on `admin_audit_logs`, backfilled from `access_recording_id` through `recording_studio_recordings`. New inserts stamp it. Existing rows stay in the same unpartitioned table.
- `config.logs_retention` (default `:indefinite`). Registration always uses `:indefinite` because RS_Logs does not clean a log that has no summaries.
- `bin/rails generate recording_studio_admin:logs` for existing hosts (adds `root_recording_id` only).

### Upgrade notes

- Bump to `2.6.0`. Pin `recording_studio_logs` to GitHub tag `v0.5.0`.
- Run `bin/rails generate recording_studio_logs:migrations` if Logs run tables are not already present, then `recording_studio_admin:logs` (existing hosts) and `db:migrate`.
- Leave `config.logs_retention` as `:indefinite`. Do not schedule Logs partition or retention jobs for this table.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-260).

## 2.5.1 - 2026-10-20

### Changed

- The built-in Admin activity overview widget stays on the Admin activity
  logs **section** and is no longer attached to the `admin_activity_logs`
  screen.
- Date range and Group by on that screen sit inline above the content.
  Outcome, Resource key, and table search stay in the filter modal.
- The section's "View admin activity logs" link remains non-primary
  (`style: :secondary`).

### Upgrade notes

- If a host copied the overview widget onto `/admin/screens/admin_activity_logs`,
  remove that `widget` line so the card lives only on the section.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-251).

## 2.5.0 - 2026-10-20

### Changed

- `AdminActivityLogsSupport.date_series` now returns every hour/day/week/month/year
  bucket in the selected date range, including buckets with a count of `0`, in
  order. Screens that already call this helper (MCP Usage, AI, agent runs, and
  admin activity logs) pick up the filled series with no caller changes.
- Ranges that would produce more than `1_000` buckets (for example hour grouping
  over a year) keep the previous sparse series so charts stay bounded.

### Upgrade notes

- Chart series from `date_series` can include extra `{ x:, y: 0 }` points for
  empty buckets. The method signature is unchanged.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-250).

## 2.4.0 - 2026-10-19

### Fixed

- Admin activity logs and other screens render with Flatpack `0.1.254`.
  Card `style: :outlined` was removed in Flatpack `0.1.237`. Those cards now
  use `border: :strong` (surface fill, 2px border), which matches the old
  outlined look.

### Changed

- Engine, dummy, and gemspec pin `flat_pack` to `~> 0.1.254` (git tag
  `v0.1.254`).

### Upgrade notes

- Bump the host `flat_pack` pin to git tag `v0.1.254` or newer. Admin
  `2.4.0` requires `flat_pack ~> 0.1.254`.
- Host cards that still pass `style: :outlined` need `border: :strong`.
  Colour styles are `:default`, `:shaded`, `:brand`, `:brand_subtle`, and
  `:gradient`.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-240).

## 2.3.3 - 2026-10-16

### Changed

- Dummy and engine Gemfiles pin RecordingStudioTrashable to `v0.11.0`
  (`436cbb8`). Trashable 0.11 requires RecordingStudio `~> 4.7`, so those
  Gemfiles also pin RecordingStudio to `v4.7.0`.

## 2.3.2 - 2026-10-14

### Changed

- Dummy and engine Gemfiles pin RecordingStudio Accessible to `v0.18.0`.

## 2.3.1 - 2026-10-14

### Changed

- Dummy and engine Gemfiles pin RecordingStudio Accessible to `v0.17.0` and
  RecordingStudio to `v4.6.0`.

## 2.3.0 - 2026-10-13

### Added

- Dependency on RecordingStudioTrashable `~> 0.10` (dev/test pin `v0.10.0`,
  `require: false`) loaded only via `recording_studio_trashable/query`
- Parity tests for kept-SQL lookups under a host
  `default_scope { where.not(trashed_at: nil) }`, plus a surface test that
  Trashable's engine/importmap/capability/metrics do not load

### Changed

- `SectionRecordingResolver` finds kept section recordings with
  `unscoped.where(recording_studio_trashable_kept_sql)` when Trashable query
  helpers and `trashed_at` exist (same `unscoped` base as main; no `_active`
  unscope); otherwise keeps `unscoped.find_by(..., trashed_at: nil)`
- Admin-root examples, dummy initializer, workspace stats, and seeds use
  `where(recording_studio_trashable_kept_sql)` on the same relation base main
  used (no added `unscoped`, no `_active`)

### Upgrade notes

- Add `recording_studio_trashable` (`~> 0.10`, git tag `v0.10.0`,
  `require: false`). Admin requires `recording_studio_trashable/query` only —
  not the full Trashable engine.
- Prefer `where(...kept_sql)` over `recording_studio_trashable_active` for
  former `trashed_at: nil` filters so host `trashed_at` default scopes stay
  intact.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-230).

## 2.2.0 - 2026-10-13

### Added

- English Rails I18n keys for sections search group headings
  (`Sections` / `Screens` / `In %{title}`) and screen filter date-preset
  labels under `recording_studio.admin`
- Dummy host override for `screens.filters.date_presets.last_year` as a
  real boot-order guard (`test/dummy/config/locales`)

### Changed

- Sections search group titles and screen-filter date-preset labels resolve
  through `t(...)` / Stimulus JSON (English output unchanged)
- Existing view `t(...)` calls pass English `default:` values

### Upgrade notes

- No migration or host code change is required for English.
- To translate or override the new strings, add keys under
  `recording_studio.admin.sections.index.search_groups` and
  `recording_studio.admin.screens.filters.date_presets` in the host's
  locale files.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-220).

## 2.1.0 - 2026-10-09

### Added

- English Rails I18n keys for static interface copy in the gem's own views
  and partials (`config/locales/en.yml` under `recording_studio.admin`)

### Changed

- Static chrome in sections, screens (filters/table), widgets, and page_nav
  resolves through `t(...)` (English output unchanged)

### Upgrade notes

- No migration or host code change is required for English.
- To translate or override the defaults, add keys under
  `recording_studio.admin` in the host's locale files.
- See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-210).

## 2.0.7 - 2026-10-08

### Fixed

- Version constant now matches the git tag. It was stuck at `2.0.2` across
  tags `v2.0.2` through `v2.0.6`.

### Changed

- Includes the RecordingStudio `v4.3.0` pin bump already on main (#13).

## 2.0.4 - 2026-10-05

### Changed

- Dummy and engine Gemfiles pin RecordingStudio Accessible to `v0.11.1`.
- Dummy installs Accessible `0.8`–`0.11` migrations (dependent grants,
  invitations, string roles). Seeds and tests grant access through
  `bootstrap_owner_access!` and `grant_access` only.

## 2.0.3 - 2026-10-02

### Changed

- Dummy and engine Gemfiles pin RecordingStudio to `v4.2.2`.
- Dummy admin root PageNav assertion matches RecordingStudio `4.2.2` layout
  (`anchor_href`). Close still needs FlatPack `>= 0.1.197`; this pin keeps
  FlatPack at `v0.1.129`.

## 2.0.2

Cloud Agent install no longer fails a warm environment rebuild. Skills still
fetch at Build.

### Added

- Track `.cursor/install.sh`, `.cursor/fetch-skills.sh`, `.cursor/start.sh`,
  and `.cursor/environment.json` so Cloud Agent Builds match Billing 0.9.13.

### Fixed

- `.cursor/install.sh` skips apt, ruby-build, db:prepare, and tailwind when
  Ruby, bundle, and Postgres are already usable. A skippable provision
  failure no longer fails the Build. Fetch-skills always runs last.

### Upgrade Notes

See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-202). No host or schema
changes. Rebuild the Cloud Agent environment with Draft off so Build loads
the pack.

## 2.0.1

### Fixed

- Loading a screen chart, table, table count, or widget endpoint as a whole page (typed URL, bookmark, refresh, or a new tab) no longer renders a bare unstyled fragment. Those page loads now redirect to the screen or section page that owns the frame, keeping the current query (sort, filters, page, columns). Turbo Frame and XHR fetches are unchanged.

### Documentation

- README documents the frame endpoints under "Routing and surfaces", including how a page load is told apart from a frame fetch.

### Upgrade Notes

See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-201). Drop-in patch release: no configuration, API, or dependency changes. Custom JavaScript that fetches the frame endpoints keeps receiving the fragment.

## 2.0.0

### ⚠ BREAKING CHANGES

- Requires `recording_studio_accessible ~> 0.6` (and RecordingStudio `~> 4.1` via that stack). Hosts still on Accessible `0.3` must upgrade Accessible and RecordingStudio before installing Admin `2.0.0`.
- Removed the `AllowsAccessibleChildren` / `recording_studio_accessible_children` compatibility bridge. Enable Accessible with `RecordingStudio.enable_capability(:accessible, on: …)` on each recordable that should hold grants.
- Generated `AdminRoot` is an owned root (`shared: false`) and enables `:accessible` via the capability API.

### Added

- Dummy and docs guidance for first-staff seeding with `RecordingStudioAccessible.bootstrap_owner_access!` on an empty owned admin root (no ENV bootstrap authorizer).
- RecordingStudio `4.1` harden indexes migration in the dummy app.

### Changed

- Bumped FlatPack to `~> 0.1.129`.
- Dummy pins: RecordingStudio `v4.1.0`, Accessible `v0.6.1`, Root Switchable `v0.5.0`, FlatPack `v0.1.129`.
- Dummy Tailwind sources aligned with sibling dummies so FlatPack / engine classes are included in the build.
- Dummy Accessible initializer sets `access_actor_types = ["User"]`.

### Removed

- Dummy no longer ships `recording_studio_exportable`. Exportable `0.2.0` requires RecordingStudio `~> 4.2`; Admin still gates export UI behind `defined?(RecordingStudioExportable)`.

### Upgrade Notes

See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-200). Summary:

1. Upgrade RecordingStudio to `~> 4.1` and Accessible to `~> 0.6` (tested with Accessible `v0.6.1`) and FlatPack to `~> 0.1.129` before installing Admin `2.0.0`.
2. Replace `AllowsAccessibleChildren` / `recording_studio_accessible_children` with `RecordingStudio.enable_capability(:accessible, on: self)`.
3. Keep AdminRoot owned (`shared: false`). Do not make the admin root a shared root.
4. Configure `access_actor_types` (for example `["User"]`).
5. First staff on an empty owned admin root: `RecordingStudioAccessible.bootstrap_owner_access!(recording:, actor:)`. Later invites: `grant_access`.
6. From RecordingStudio 3.x, run `rails g recording_studio:migrations` and `db:migrate`.
7. Billing (`~> 1.1.0`), API dummy (`1.1.0`), and Notifications dummy (`1.0.0`) stay on Admin 1.x until those gems bump. Webhooks tracks this repo untagged and must pin `1.2.0` or upgrade its RS/Accessible stack before `bundle update`. Users 0.1 does not need this release; Users Phase 6 does.

## 1.2.0

### Added

- **Widget information tooltips**: widgets can define static or callable `info` text, resolved with the widget context and rendered as an accessible contextual tooltip.

## 1.1.0

### Added

- **Modal screen filters**: screens with filters now use a FlatPack modal filter control by default, including an active-filter count badge and a mobile form.
- **Configurable filter presentation**: `filter_presentation` supports `:auto`, `:inline`, and `:modal` layouts. Modal screens can keep a leading set of filters visible with `inline_count`.
- **Coordinated filter updates**: inline and modal filter forms preserve each other's active query values while refreshing the chart, table, and count Turbo frames.

### Changed

- Updated the FlatPack dependency to `~> 0.1.124`.
- Improved filter interactions to submit date ranges consistently and reset result frames before refreshed content arrives.

## 1.0.1

### Changed

- Updated `recording_studio` dependency from `v3.0.0` to `v3.0.2`.
- Default RecordingStudioAdmin engine sections and screens to RecordingStudio core's shared `recording_studio/default_layout`, while preserving global and per-surface `engine_layout` overrides for host apps.

## 1.0.0

### Added

- **RecordingStudioAdmin engine core**: a Rails mountable engine providing reusable, code-defined admin and reporting screens for Recording Studio.
- **Code-defined admin surfaces**: `Section`, `Screen`, `Widget`, `Filter`, and `Resource` APIs for defining admin interfaces entirely in Ruby.
- **Resolver layer**: `ScreenResolver` and `SectionResolver` that resolve definitions into renderable objects, supporting lazy resolution, context propagation, and widget variant selection.
- **Table rendering**: server-side column selection, sortable columns, pagination, row actions with URL safety enforcement, skeleton loading states, and export-button integration with `recording_studio_exportable`.
- **Chart rendering**: chart frame support including geo-chart integration with a world map SVG, country centroids, and Google Charts-compatible series/options helpers (`FlatPackGeoChartSupport`).
- **Widget system**: metric, chart, list, and progress widgets with compact and full view variants, async lazy-loading via Turbo frames and IntersectionObserver, and a `WidgetChangeSemantics` tone classifier.
- **Filter system**: date-range, select, and multi-select filters with proc-backed dynamic options, preset labels, and form auto-submit behavior via Stimulus.
- **Async widget loading**: configurable concurrent request limiting, retry logic, and lazy viewport detection (`AsyncWidgetsController` Stimulus controller).
- **Screen filter Stimulus controller**: manages date-range submit-on-click, Turbo Frame load/error handling, table skeleton toggling, and preset-label sync from hidden fields.
- **Admin access hardening**: configurable `authentication_method`, `authorization_method`, and `current_actor_method`; fail-closed with `401 Unauthorized` / `403 Forbidden`; private callback support; safe `Current.actor=` assignment.
- **Authorization**: `RecordingStudioAdmin::Authorization` module with `AuthorizationFailed` error, surface-level auth overrides, and `authorize_admin_action!` integration.
- **Admin action auditing**: `AdminActionAudit` concern and `AdminActionAudit` model for logging admin actions with actor, recording, and parameters.
- **Admin activity logs**: `AdminActivityLogsScreen`, `AdminActivityLogsSection`, `AdminActivityLogsWidget`, and `AdminActivityLogsSupport` providing built-in audit-trail screens.
- **Configuration**: `RecordingStudioAdmin.configure` block supporting `authentication_method`, `authorization_method`, `current_actor_method`, `default_mount_path`, `async_widgets` settings, and `blast_radius` risk limits.
- **Generators**:
  - `recording_studio_admin:install` — mounts the engine, validates `mount_path`, and writes an initializer with auth configuration.
  - `recording_studio_admin:admin_root` — scaffolds an editable admin root recordable with access controls.
  - `recording_studio_admin:resource` — generates admin CRUD screens with form, actions, and table configuration.
  - `recording_studio_admin:resource_form` — generates form partials for admin resources.
  - `recording_studio_admin:resource_action` — generates custom admin actions.
- **Registry**: centralized `RecordingStudioAdmin::Registry` for registering sections, screens, resources, and widgets with duplicate detection and lookup.
- **`AllowsAdminSections`**: mixin for host models to declare associated admin sections.
- **`BlastRadius`**: risk-assessment utility for admin actions.
- **Context/Period**: `Context` and `Period` value objects for time-bounded admin contexts with preset support.
- **`TableCellRenderer`**: centralized cell rendering with type-aware formatting and row-action URL safety.
- **`URLSafety`**: URL sanitization rules for row actions, ensuring only safe schemes and hosts.
- **`RecordingStudioAccessibleCompatibility`**: bridge for `recording_studio_accessible` integration, including avatar rendering.
- **`Surface`**: mount-point abstraction carrying auth configuration, context, and layout selection.
- **`Resource`**: resource definition API with fields, actions, and form configuration.
- **Dummy app**: admin summary page, four example screens (API Requests, Users, Admin Activity Logs, Export Logs), seed data, database migrations, and FlatPack-themed layouts.
- **View components and partials**: screen show, section index/show, widget frames, chart frames, table frames with Turbo, table count, table skeleton, and page shell layout.
- **JavaScript controllers**: `async_widgets_controller`, `screen_filters_controller` (Stimulus).
- **Geo chart helper**: `GeoChartHelper` with world map SVG asset, country centroids, and Google Charts geo-chart series/options normalization.
- **Widget rendering helper**: `WidgetRenderingHelper` with presenter integration, async frame helpers, and frame-ID generation.

### Changed

- **Namespace**: renamed the engine namespace across all files, modules, routes, and configuration.
- **Dependencies**: added `flat_pack ~> 0.1.103`, `recording_studio_accessible ~> 0.3`; pinned dev/test dependencies to `flat_pack`, `recording_studio`, `recording_studio_accessible`, and `recording_studio_exportable` from GitHub.
- **Routes**: replaced `HomeController#index` root with `SectionsController#index`; added RESTful routes for sections, screens, widgets, charts, tables, and table counts.
- **CI**: renamed the test database to `recording_studio_admin_test`.
- **RuboCop**: expanded exclusions for generated templates, resolvers, helpers, and large core files.
- **Rake test tasks**: added `bundle install` guard before dummy app test runs.
- **README**: rewritten from gem template docs to full RecordingStudioAdmin documentation covering quick start, admin root scaffolding, engine screens, and configuration.
- **Copilot instructions**: updated to reflect `RecordingStudioAdmin` conventions, FlatPack UI rules, and current test/repo patterns.

### Removed

- **Template-era infrastructure**: `ApplicationController`, `HomeController`, legacy initializer, rename script, private-gem migration notes, RecordingStudio v3 update summary docs, template services (`BaseService`, `ExampleService`), and template hooks.

[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.35.0...HEAD
[2.35.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.34.1...v2.35.0
[2.34.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.34.0...v2.34.1
[2.34.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.33.1...v2.34.0
[2.33.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.33.0...v2.33.1
[2.33.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.32.0...v2.33.0
[2.32.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.31.0...v2.32.0
[2.31.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.30.0...v2.31.0
[2.30.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.29.0...v2.30.0
[2.29.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.28.0...v2.29.0
[2.28.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.27.1...v2.28.0
[2.27.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.27.0...v2.27.1
[2.27.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.26.0...v2.27.0
[2.26.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.25.1...v2.26.0
[2.25.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.25.0...v2.25.1
[2.25.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.24.0...v2.25.0
[2.24.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.23.0...v2.24.0
[2.23.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.22.0...v2.23.0
[2.22.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.21.1...v2.22.0
[2.21.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.21.0...v2.21.1
[2.21.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.20.1...v2.21.0
[2.20.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.20.0...v2.20.1
[2.20.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.19.1...v2.20.0
[2.19.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.19.0...v2.19.1
[2.10.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.9.3...v2.10.0
[2.9.3]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.9.2...v2.9.3
[2.9.2]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.9.1...v2.9.2
[2.9.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.9.0...v2.9.1
[2.9.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.8.2...v2.9.0
[2.8.2]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.8.1...v2.8.2
[2.6.2]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.6.1...v2.6.2
[2.6.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.6.0...v2.6.1
[2.6.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.5.1...v2.6.0
[2.5.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.5.0...v2.5.1
[2.5.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.4.0...v2.5.0
[2.4.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.3.3...v2.4.0
[2.3.3]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.3.2...v2.3.3
[2.3.2]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.3.1...v2.3.2
[2.3.1]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.3.0...v2.3.1
[2.3.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.1.0...v2.2.0
[2.0.4]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.0.3...v2.0.4
[2.0.3]: https://github.com/bowerbird-app/RecordingStudio_admin/compare/v2.0.2...v2.0.3
