# RecordingStudioAdmin

`RecordingStudioAdmin` is the canonical Rails engine for reusable Recording Studio admin and reporting screens.

It provides two separate capabilities:

- **Admin root scaffolding**: optional, generated host-app files for an editable sitewide admin root recordable.
- **Reusable admin screen engine**: code-defined sections, screens, registered admin actions, widgets, filters, charts, tables, and resolvers that can be mounted anywhere.

The old admin gem is not an implementation guide for this replacement.

## Upgrading

Admin `2.35.0` bumps development and dummy git tags to Recording Studio `v7.17.0` (`~> 7.8`), Flatpack `v0.5.42` (`~> 0.5`), Accessible `v0.71.0` (`~> 0.71`), Logs `v0.10.0` (`~> 0.10`), Metrics `v0.12.0` (`~> 0.12`), Orderable `v0.13.0` (`~> 0.12`), and Trashable `v1.4.0` (`~> 1.3`). The dummy also pins Exportable `v0.8.1` (`~> 0.8`), Root Switchable `v0.23.0` (`~> 0.23`), and Cache `v0.11.0` (`~> 0.11`). Gemspec floors stay the same. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2350).

Admin `2.34.1` shows the actor's name or email on the Admin activity logs Actor column. A missing actor still shows `Type #id`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2341).

Admin `2.34.0` adds `RecordingStudioAdmin.screen_path` and `RecordingStudioAdmin.section_path` so jobs and sibling gems can build admin links without a request. They return `nil` when Admin is not mounted. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2340).

Admin `2.33.1` opens the admin home **Menu** button in a navigable FlatPack modal (`id: "admin-menu"`, `src: "/admin/menu"`). `GET /admin/menu` and `GET /admin/sections` stay full pages. A copied `home/show` keeps the Menu link until that copy uses the modal. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2331).

`GET /admin` is the admin home. It shows saved widgets in order. `GET /admin/menu` is the searchable menu, and `GET /admin/sections` still opens that menu. Menu modals load `src: "/admin/menu"`. Menu stays in the top nav and opens that menu in a modal. People who can edit the admin root open Manage widgets from the overflow menu, then add, reorder, and remove widgets. Hosts add an `AdminHomeWidget` recordable, turn Ordering on for the admin root, and run the Orderable and Trashable migrations. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2330).

Admin `2.32.0` can open the admin menu inside a Flatpack modal. `GET /admin` and `GET /admin/sections` stay full pages. A navigable modal (`navigable: true`, `src: "/admin"`) receives `FlatPack::Modal::Screen`. A plain `admin-home` frame with `target="_top"` still extracts the menu. Choosing a row leaves the modal. Search inside a dialog does not change the page underneath. Use `align: :start`, `body_height_mode: :fixed`, and `body_height: "min(65vh, 36rem)"` so the dialog stays put while the list filters. No host action is required to keep the full page. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2320).

Admin `2.31.0` lets a host or addon render a registered screen on its own URL with `RecordingStudioAdmin::InlineScreen` and `render_recording_studio_admin_screen`. The host keeps its layout, title, and page nav. Turbo frames stay on `request.path`. The host authenticates. Accessible still runs on the host-supplied recording. A copied `screens/show` that still uses relative partials works only from `ScreensController`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2310).

Admin `2.30.0` puts the screen filter bar in one `FlatPack::OverflowRow`. Inline filters and the Filters button stay on a single row that scrolls sideways. The scrollbar stays hidden, and a fade marks the trailing edge when more is off-screen. Inline fields use `min-w-48` below `md` and `md:min-w-64` from there up. No host action is needed. A copied `screens/_filters` keeps wrapping until it uses OverflowRow. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2300).

Admin `2.29.0` lays screen widgets out in a Flatpack carousel. Compact widgets stay in one row and card widgets stay in a second. A phone shows one widget, a tablet shows two, and a desktop shows three, with the next widget peeking in. The row bleeds to the page padding. Indicators and the counter stay off. Previous and next show when a row has more than three widgets. Section pages still use the grid. A copied `screens/show` keeps the three-column grid until it uses the carousel. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2290).

Admin `2.28.0` puts the admin home type filter in the search field. The control is a dropdown for All, Sections, Screens, and Links. Typing still filters on the page. `?q=` and `type=` still filter on the server. With JavaScript off, submitting the form sends both fields. Hosts need Flatpack `>= 0.5.10`. Development and dummy pins use tag `v0.5.10`. A copied `home/show` keeps the separate type buttons until it uses the trailing select. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2280).

Admin `2.27.1` renders page nav action buttons at medium size. Primary, secondary, and destructive use `size: :md`. No host action is needed. A copied `shared/_page_nav` keeps `:sm` until that copy uses `:md`. Recording Studio's default layout still draws these buttons at `:sm`. Development and dummy pins use Flatpack tag `v0.3.8`. The gemspec stays `>= 0.2.4`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2271).

Admin `2.27.0` filters the admin home in the browser. The page embeds the sections, screens, and links the current actor may open, and typing filters those rows without a request. `?q=` and `type=` still filter on the server. No host action is needed. A copied `home/show` keeps submitting on each keystroke until it is updated. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2270).

Admin `2.26.0` adds `column:` on a `:within` filter. It defaults to `:id`. `column: :recording_id` narrows rows that store a recording id on another column. The ids still come from the within catalog. Downloadable can replace its `WithinLogFilter` prepend with that option. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2260).

Admin `2.25.1` sets `target="_top"` on the admin home Turbo frame. A section, screen, or registered link opens as a full page. Search and the type filters still set `data-turbo-frame="admin-home"`. A copied `home/show` keeps those links inside the frame until it sets `target: "_top"`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2251).

Admin `2.25.0` renders a screen widget with its declared `view_variant`. Omit it and the widget stays compact. `:card` renders the full card. The async widget frame and `ScreenWidgetsController` accept `card` and `compact`. Any other `widget_render_variant` renders compact. A copied `screens/show` that still passes `variant: :compact` for every widget keeps every widget compact. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2250).

Admin `2.25.0` adds `access_avatars` on a section. The default is true, so a section page still shows Accessible avatars and + Access. `access_avatars false` hides both on that section. A copied `sections/show` still shows them until it checks `@section.access_avatars`. A helper prepend that blanks avatars on every section can be deleted. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2250).

Admin `2.25.0` lets a screen filter step aside with `skip_if:`. The lambda receives the screen context and can read `filter_value` for another filter. A true result leaves that filter out of the table, the summary, the previous-period comparison, and async widget frames. The control still renders. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2250).

Admin `2.24.0` uses compact value-axis labels on screen count charts (`2.4K`, `1.2M`). The tooltip uses the same short form. Charts that are not counts, and widget charts, stay as they are. The gemspec requires Flatpack `>= 0.2.4`. Development and dummy pins use tag `v0.2.4`. A copied screen chart partial needs `compact_ticks:` to show the short labels. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2240).

Admin `2.23.0` makes `/admin` an admin home. Register shortcuts with `RecordingStudioAdmin.register_link`. With no query the home lists links, then sections, in one list. A query hides that list and ranks matching sections, screens, and links. As of `2.27.0`, typing applies that ranking in the browser. A request with `?q=` still ranks on the server. `group` is searchable and is not a heading. `visible_if` only hides a link. It does not protect the page that path opens. `GET /admin/sections` renders the same home. Copy moved from `recording_studio.admin.sections.index` to `recording_studio.admin.home`. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2230).

Admin `2.22.0` adds `metadata[:unit_prefix]` for numeric widget metrics. Compact `3432.5` with `$` shows as `$3.4K`, and the tooltip shows `$3,432.5`. A negative sign stays in front of the prefix. A string value is left as written. A full-size card shows the prefix on the value and shows `unit_label` as muted text beside it. Widgets that omit the prefix keep the same number. A copied `_widget` partial needs the same update. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2220).

Admin `2.21.1` replaces a full widget's secondary "More" link with an icon-only ghost button (`arrow-up-right`, `size: :xs`). The tooltip and the accessible name stay `Open %{label}`. Compact widgets, titles, and values stay the same. `recording_studio.admin.widgets.more` is no longer rendered. A copied `_widget` partial keeps "More" until it is updated. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2211).

Admin `2.21.0` makes the sections search page the admin home. `GET /admin` and `GET /admin/sections` both render that page. A section opens at `GET /admin/sections/:key`. The `root_section` surface option is gone. Delete it from `recording_studio_admin_for` and from `config.surface`. A section that used to be the home stays on the search list. Page nav back and close still follow the anchor, and a missing anchor falls back to the search page. There is no compatibility shim. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2210).

Admin `2.20.1` renders sections index group headings with Flatpack Heading, and item subtitles plus the empty search and empty list messages with Flatpack Text. Search, filters, and i18n keys stay the same. A copied sections index view keeps its own markup. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2201).

Admin `2.20.0` bumps development and dummy git tags to Recording Studio `v7.8.0` (`~> 7.8`), Flatpack `v0.2.0` (`~> 0.2`), Accessible `v0.58.0` (`~> 0.58`), Logs `v0.9.0` (`~> 0.9`), Metrics `v0.10.0` (`~> 0.10`), and Trashable `v1.3.0` (`~> 1.3`). The dummy also pins Exportable `v0.8.0` (`~> 0.8`), Root Switchable `v0.17.0` (`~> 0.17`), and Cache `v0.8.0` (`~> 0.8`). Gemspec floors stay the same. Host apps MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not. flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2200).

Admin `2.19.1` bumps development and dummy git tags to Recording Studio `v7.7.2`, Flatpack `v0.1.379`, Accessible `v0.54.1`, Logs `v0.8.2`, Metrics `v0.9.2`, and Trashable `v1.2.3`. The dummy also pins Exportable `v0.7.1`, Root Switchable `v0.16.1`, and Cache `v0.7.1`. Gemspec floors stay the same. Host apps MUST run the Recording Studio 7.4, 7.5, and 7.7 migrations. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2191).

Admin `2.19.0` adds `default:` on select filters. A missing param selects that value when it is allowed. All still submits a blank param and means every row. This is an additive feat, not feat!. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2190).

Admin `2.18.0` keeps the same Recording Studio floors and lets 0.x and 1.x addons resolve through the next major below 2.0. Core stays `>= 7.0.0, < 8.0`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2180).

Admin `2.17.0` masks filtered attributes in audit metadata, rejects hrefs that contain a backslash, a control character, or whitespace, and enforces CSRF on the engine controller. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2170).

Admin `2.16.0` requires Recording Studio `>= 7.0, < 8.0`. `root_recording_for` only finds a root. Create one with `RecordingStudio.create_root_recording!(recordable, actor:)`. `authorize_write` must allow that create when `root_recording` is nil. A backed section creates a missing `parent:` root and fails closed when the parent is missing. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2160).

Admin `2.15.0` requires Accessible `>= 0.43.0`. `config.site_admin_recording_resolver` is gone. Set `RecordingStudioAccessible.configuration.admin_root_resolver` to the kept admin root recording. Site-wide screens resolve only when the current access recording is that root and `RecordingStudioAccessible.admin?` allows the actor. A missing root fails closed. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2150).

Admin `2.14.0` reads kept recordings with `RecordingStudio::Recording.kept` (Recording Studio `>= 6.14.0`, Trashable `>= 0.16.0`). Section lookup uses `unscoped.kept`. Host resolvers that still call `recording_studio_trashable_kept_sql` switch to `kept`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2140).

Admin `2.13.1` asks "Are you sure?" before a destructive row or resource action when `confirm:` is blank. A delete with no `destructive:` value is destructive. An explicit `confirm:` is kept. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2131).

Admin `2.13.0` adds `blank_label:` and `humanize_options: false` on select filters. Default labels stay humanized. This is an additive feat, not feat!. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2130).

Admin `2.12.1` hides the chart background grid on screen charts, full widget charts, and compact charts. Geo charts are unchanged. A widget draws the grid again with `chart_options: { grid: { show: true } }`. A screen chart passes the same hash to `options`. Host options are deep-merged last. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2121).

Admin `2.12.0` adds scoped screens. `scopeable recordable_types:` names the types a screen may list under the access recording. `context.scoped_recordings` returns that subtree. A `:within` filter lets a person pick one named item and see that item plus everything under it. `scope` stays the Root Switchable param. Filter `label:` sets the field label. This is an additive feat, not feat!. Screens that do not call `scopeable` behave as before. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2120).

Admin `2.11.0` adds `RecordingStudioAdmin::DateAxisLabels` and uses it for built-in chart date series. Method signatures stay the same. This is an additive feat, not feat!. Exact label strings in host tests may need updating. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2110).

Admin `2.10.0` passes the request `RecordingStudioAdmin::Context` into select filter `values` / `options` callables that accept an argument. Zero-arg callables stay as they are. Use `context.controller.current_root_recording` when dropdown options should match the table's root. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2100).

Admin `2.9.3` uses the FlatPack `v0.1.341` Page Nav spec block (`with_back` / `with_close`) in `recording_studio_admin_page_heading`. Hosts should drop prepends and copied views that kept Close. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-293).

Admin `2.9.2` is ready for Recording Studio core `6.5.0` fail-closed writes. Section and audit `record!` calls pass `actor:` from the admin context. Hosts must set `config.authorize_write` before that core release (`AuthorizationError` without it, `ActorRequired` without an actor). Dummy uses Accessible `:edit` on the root, not `actor.present?`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-292).

Admin `2.9.1` caps Recording Studio at `>= 6.3.0, < 7` and re-pins Accessible `v0.24.1` (dummy Exportable `v0.5.12`). Core stays `v6.3.0`, FlatPack `v0.1.341`, `view_component` `4.20.0`. Engine screens keep core's Default Layout when `config.layout` is unset. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-291).

Admin `2.9.0` pins Logs `v0.7.3`, Metrics `v0.7.2`, and Trashable `v0.12.2` (dummy Root Switchable `v0.11.4`, Cache `v0.6.2`). The install generator leaves `config.layout` unset. Export tokens pass `source: "recording_studio_admin"` without mutating Exportable `trusted_export_sources`. Hosts must allowlist that source or Admin exports return no token. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-290).

Hosts using RecordingStudio_exportable `>= 0.5.11` must set `config.current_actor`. Otherwise the export POST returns 403. See [docs/UPGRADING.md](docs/UPGRADING.md#recordingstudio-exportable-0511).

Admin `2.8.2` lets FlatPack Apply submit date range filters. Filters pass `preset_name:` and drop the Admin click handler. Gemspec FlatPack is `>= 0.1.341`. Development and dummy pins use tag `v0.1.341`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-282).

Admin `2.8.1` makes `:last_4_weeks` a 27-day window. `Period.from_duration(4.weeks)` is still 28 days back. Hosts can set `config.current_root_recording_resolver` (or the same attribute on a surface) to a `call(context)` callable. Unset keeps the public `current_root_recording` method, then RootSwitchable. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-281).

Admin `2.8.0` adds FlatPack's last-30-days date-range preset on Admin filters and whole-number ticks on count charts. Gemspec FlatPack is `>= 0.1.331`. Development and dummy pins use tag `v0.1.331`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-280).

Admin `2.7.3` is a housekeeping patch on `2.7.2`. Runtime requirements are in [Requirements](#requirements). See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-273).

Admin `2.7.2` is a pin-only bump. The gemspec depends on RecordingStudio `>= 6.3.0` with no minor ceiling. Development and dummy pins are RecordingStudio `v6.3.0`, Flatpack `v0.1.328`, Accessible `v0.23.1`, Logs `v0.7.1`, Metrics `v0.7.0`, Trashable `v0.12.0`, and `view_component` `4.20.0`. Dummy root switchable is `v0.11.0` with Cache `v0.6.0`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-272).

Admin `2.7.1` compact widgets stack the title above the metric and clip the mini chart to its box. Full widget cards share `h-[26rem]`, with a 200px chart and at most 5 list items. `config.engine_layout` is now `config.layout`. Page titles use `content_for :title` and `:subtitle`. Back and close use `flat_pack_page_nav`. Page actions use `register_page_nav`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-271).

Hosts moving from Admin `1.x` (Accessible `~> 0.3`, RecordingStudio 3.x) to `2.0.0` should follow [docs/UPGRADING.md](docs/UPGRADING.md). That release requires Accessible `~> 0.6` and RecordingStudio `~> 4.1`.

Admin `2.3.0` adds RecordingStudioTrashable `~> 0.10` (query-only). Admin `2.14.0`
replaces those trash helpers with `RecordingStudio::Recording.kept`. See
[docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-230).

Admin `2.4.0` requires FlatPack `~> 0.1.254` (git tag `v0.1.254`). Hosts'
own Card `style: :outlined` overrides must move to `border: :strong`. See
[docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-240).

Admin `2.5.0` fills empty buckets in `AdminActivityLogsSupport.date_series`
(zeros for missing hours/days/weeks/months/years in the selected range). The
method signature is unchanged. See
[docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-250).

Admin `2.5.1` keeps the Admin activity overview widget on the Admin activity
logs section (not the screen) and shows Date range / Group by inline on that
screen. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-251).

Admin `2.6.0` registers the host `admin_audit_logs` table with
RecordingStudioLogs. Existing rows stay. There is no summary table. Retention
stays `:indefinite` because RS_Logs does not clean a log with no summaries.
The current Logs constraint is `>= 0.4.1, < 1.0` (development and dummy pin
`v0.7.3`). See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-260).

## Quick start

1. Add the gem to the host app and run the install generator:

```bash
bin/rails generate recording_studio_admin:install
```

2. Mount an admin surface, usually at `/admin`:

```ruby
mount RecordingStudioAccessible::Engine, at: "/admin/access"
recording_studio_admin_for :admin, at: "/admin"
```

3. Configure authentication, actor lookup, and the current access recording:

```ruby
RecordingStudioAdmin.configure do |config|
  config.default_mount_path = "/admin"
  config.authentication_method = :authenticate_user!
  config.current_actor_method = :current_user
  config.access_recording_resolver = ->(context) { context.controller.current_root_recording }
end
```

4. Define screens and sections in app-owned admin capability folders, then load and register those capabilities from a `to_prepare` block so development reloads stay correct:

```text
app/admin/
  manifest.rb
  api/
    manifest.rb
    section.rb
    api_requests/
      screen.rb
      chart.rb
      table.rb
      widgets/
        api_activity.rb
  root/
    manifest.rb
    section.rb
```

```ruby
module AdminScreens
  def self.load!
    # Load or reload app/admin definition files here.
  end

  def self.register!
    Root.register!
    Api.register!
  end

  class ApiRequests < RecordingStudioAdmin::Screen
    key "api_requests"
    title "API requests"
    query { |_context| ApiRequest.all }
    filter :date_range, field: :created_at, default: :last_30_days

    chart do
      title "Requests over time"
      type :line
      series do |context|
        [
          {
            name: "Requests",
            data: context.query_result.relation.group(:created_at).count.map { |x, y| { x: x, y: y } }
          }
        ]
      end
    end

    table do
      column :created_at
      column :path
      column :status
    end

    widget "widgets.api_requests.api_activity"
  end

  ApiRequestsActivityWidget = RecordingStudioAdmin::Widget.new("widgets.api_requests.api_activity") do
    type :number
    title "API activity"
    value { |context| context.query_result.count }
    link_to { |context| context.admin_screen_path("api_requests") }
  end

  class RootSection < RecordingStudioAdmin::Section
    key "root"
    title "Admin summary"
    link :requests, text: "View API requests", url: ->(context) { context.admin_screen_path("api_requests") }
    widget "widgets.api_requests.api_activity", view_variant: :compact
  end
end

Rails.application.config.to_prepare do
  load Rails.root.join("app/admin/manifest.rb")

  AdminScreens.load!
  RecordingStudioAdmin.register_widget(AdminScreens::ApiRequestsActivityWidget)
  AdminScreens.register!
end
```

If the files under `app/admin` are manifest-loaded instead of named for Zeitwerk constants, ignore that folder in `config/application.rb`:

```ruby
Rails.autoloaders.main.ignore(root.join("app/admin"))
```

The dummy app keeps one top-level `app/admin/manifest.rb` for file reloading, plus one `manifest.rb` per capability folder for `register!` calls.

5. Link to screens and sections with the context helpers:

```ruby
context.admin_screen_path("api_requests")
context.admin_section_path("root")
context.admin_sections_path
```

Background jobs and sibling gems can build the same links without a request, controller, or `Context`:

```ruby
RecordingStudioAdmin.screen_path(:ai_calls, run_status: "failed")
RecordingStudioAdmin.section_path("webhooks")
RecordingStudioAdmin.screen_path("ai_calls", surface: :stats)
```

`screen_path` and `section_path` return a path for a registered screen or section. They return `nil` when the key is blank or unregistered, when Admin is not mounted, when `surface:` names an unregistered mount, or when several mounts exist and none matches `default_mount_path`. Query keys with `nil` values are omitted.

6. Render a screen on a host or addon page when the URL is not `/admin`. Include `RecordingStudioAdmin::InlineScreen`. The host authenticates the actor and supplies the recording Accessible should check. Call `return if recording_studio_admin_inline_screen(...)` so Turbo frame requests render only the frame. Render the body with `render_recording_studio_admin_screen(@screen)` so the host keeps its title and page nav:

```ruby
class Embeds::StatsController < ApplicationController
  include RecordingStudioAdmin::InlineScreen

  def show
    return if recording_studio_admin_inline_screen(
      EmbedStatsScreen,
      access_recording: @embed.recording
    )
  end
end
```

```erb
<%= render_recording_studio_admin_screen(@screen) %>
```

`recording_studio_admin_inline_screen` accepts a screen class or a registered key. Optional `actor:` and `access_recording:` override the current actor and the Accessible recording. Filter, chart, table, and table-count frames stay on `request.path`. Widgets render in the first response.

Resources register admin actions that can be linked from screen tables while keeping authorization tied to the owning admin section. Read actions use the configured admin role by default; non-GET or destructive actions require `:admin` by default, and GET links that back a later mutation should declare `required_role: :admin`. The host app owns the controller, route, view, params, and tests for the mutation itself:

```ruby
class AdminScreens::UsersResource < RecordingStudioAdmin::Resource
  key "users"
  section "users"

  action :edit,
         text: "Edit user",
         icon: "pencil-square",
         url: lambda { |row, context|
           user = User.find_by(email: row.email)
           context.controller.main_app.edit_admin_user_path(user) if user
         },
         required_role: :admin

  action :flag_email,
         text: "Flag email",
         icon: "flag",
         method: :post,
         confirm: ->(row, _context) { "Flag #{row.email}?" },
         url: lambda { |row, context|
           user = User.find_by(email: row.email)
           context.controller.main_app.flag_email_admin_user_path(user) if user
         }
end
```

Host controllers call `RecordingStudioAdmin.authorize_resource!(key: "users", action: :edit, context: recording_studio_admin_context, record: @user, audit: true, audit_action: :update)` before changing records. That check authorizes against the resource's owning admin section/access recording and the action's `required_role`, not the edited record.

Mutating host controllers should wrap the change with `perform_recording_studio_admin_action!`. The wrapper emits one admin audit event with a final outcome such as `performed`, `validation_failed`, `failed`, or `denied`; configure `RecordingStudioAdmin.configuration.admin_action_auditor` to write those events to a dedicated audit/log database. Recording Studio events are optional and can be added inside the block when the changed recordable should receive domain history or revert support.

Audit metadata is passed through `ActiveSupport::ParameterFilter`. The list is `Rails.application.config.filter_parameters` plus `config.audit_filtered_attributes`, which defaults to `[]`. Strings, symbols, and regular expressions are allowed. A matching `changes` entry keeps both sides, and each side is `[FILTERED]`. The same filter runs on metadata passed into the audit and into `recording_studio_event`.

The generated host-app admin root page can also list and search the currently available admin destinations:

```ruby
sections = recording_studio_admin_context.available_admin_sections(
  recording: recording_studio_admin_access_recording
)

items = recording_studio_admin_context.available_admin_items(
  recording: recording_studio_admin_access_recording,
  include: %i[sections screens links]
)

widgets = recording_studio_admin_context.available_admin_widgets(
  recording: recording_studio_admin_access_recording,
  include: %i[section_widgets linked_screen_widgets]
)
```

## Requirements

Runtime (gemspec):

- Ruby `>= 3.3.0`
- Rails `~> 8.1.0`
- RecordingStudio `>= 7.0, < 8.0`
- RecordingStudioAccessible `>= 0.43.1, < 2.0`
- RecordingStudioLogs `>= 0.4.1, < 2.0`
- RecordingStudioTrashable `>= 0.16.1, < 2.0`
- FlatPack `>= 0.5.10`
- view_component `>= 4.14, < 5`

Development Gemfile pins:

- RecordingStudio `v7.17.0` (`~> 7.8`)
- Accessible `v0.71.0` (`~> 0.71`)
- Logs `v0.10.0` (`~> 0.10`)
- Orderable `v0.13.0` (`~> 0.12`)
- Trashable `v1.4.0` (`~> 1.3`, `require: false`)
- Metrics `v0.12.0` (`~> 0.12`, `require: false`)
- Flatpack tag `v0.5.42` (`~> 0.5`)
- `view_component` `~> 4.20`

Dummy Gemfile pins:

- RecordingStudio `v7.17.0` (`~> 7.8`)
- Accessible `v0.71.0` (`~> 0.71`)
- Exportable `v0.8.1` (`~> 0.8`)
- Logs `v0.10.0` (`~> 0.10`)
- Orderable `v0.13.0` (`~> 0.12`)
- Trashable `v1.4.0` (`~> 1.3`, `require: false`)
- Metrics `v0.12.0` (`~> 0.12`)
- Flatpack tag `v0.5.42` (`~> 0.5`)
- Root Switchable `v0.23.0` (`~> 0.23`) with Cache `v0.11.0` (`~> 0.11`)
- `view_component` `~> 4.20`
- `simplecov` `~> 1.1`

`RecordingStudioAccessible` is required. Enable Accessible on the admin root (and any other recordable that should hold grants) with `RecordingStudio.enable_capability(:accessible, on: self)`. Keep the admin root owned (`shared: false`).

Recordable types opt into admin sections with `RecordingStudioAdmin::AllowsAdminSections`:

```ruby
class AdminRoot < ApplicationRecord
  include RecordingStudio::Recordable
  include RecordingStudioAdmin::AllowsAdminSections

  recording_studio_recordable label: "Admin", root: true, shared: false
  RecordingStudio.enable_capability(:accessible, on: self)

  recording_studio_admin_sections do
    section :root
    section :api
    section :users
    section :jobs
  end
end
```

For the first staff grant on an empty owned admin root, use Accessible bootstrap (no ENV authorizer):

```ruby
admin_root = AdminRoot.find_by!(name: "Admin")
admin_root_recording = RecordingStudio.create_root_recording!(admin_root, actor: first_staff_user)
RecordingStudioAccessible.bootstrap_owner_access!(
  recording: admin_root_recording,
  actor: first_staff_user
)
```

After that, continue with `grant_access` for additional staff. Configure `access_actor_types` in the Accessible initializer.

Registering a section defines the reusable admin capability. Enabling it on a recordable type decides where it appears.

The engine protects mounted screens through a configurable host-app authentication hook plus a mandatory context-owned `RecordingStudio::Recording` access target. By default it calls `authenticate_user!`, reads the actor from `current_user`, and checks `RecordingStudioAccessible.authorized?` with role `:view` before resolving sections, widgets, or screen queries:

```ruby
RecordingStudioAdmin.configure do |config|
  config.authentication_method = :authenticate_user!
  config.current_actor_method = :current_user
  config.access_recording_resolver = lambda do |context|
    context.controller.current_root_recording
  end
end
```

If the configured authentication method is unavailable, the engine returns `401 Unauthorized` instead of rendering admin data.
If the access recording is unavailable or `RecordingStudioAccessible` denies access for the current actor, the engine returns `403 Forbidden`.

Set `config.current_root_recording_resolver` when admin screens should not follow the host's switched product root. The callable is `call(context)`. A `nil` return skips the product-root check. Leave it unset to keep the controller's public `current_root_recording`, then RootSwitchable. A surface can set `current_root_recording_resolver` the same way.

## Routing and surfaces

Mount the screen engine wherever you need admin or reporting screens. Prefer `recording_studio_admin_for` for new apps; it mounts the engine and registers a named surface in one step:

```ruby
mount RecordingStudioAccessible::Engine, at: "/admin/access"
recording_studio_admin_for :admin, at: "/admin"
```

A surface is a route entrypoint for a specific admin/reporting experience. Definitions stay globally registered, while the surface resolves the current access recording and that recording's recordable type decides which section keys are enabled.

Different surfaces can expose different recordables and section sets:

```ruby
mount RecordingStudioAccessible::Engine, at: "/admin/access"
recording_studio_admin_for :admin, at: "/admin"
recording_studio_admin_for :stats, at: "/stats"

RecordingStudioAdmin.configure do |config|
  config.surface :stats do |surface|
    surface.authentication_method = :authenticate_user!
    surface.current_actor_method = :current_user
    surface.access_recording_resolver = ->(context) { context.controller.current_user_recording }
    surface.layout = "application" # optional: override RecordingStudio's default layout
  end
end
```

By default, mounted admin sections and screens use RecordingStudio core's shared `recording_studio/default_layout`.
Set `config.layout` globally or `surface.layout` per surface when the host app should supply its own
layout instead. `nil` falls through to `RecordingStudio.configuration.layout`, then that default name.
`false` renders no layout. A callable is invoked as `call(controller:)`.

For legacy or minimal setup, mounting the engine directly still works:

```ruby
mount RecordingStudioAdmin::Engine, at: "/admin"
```

The engine exposes explicit routes only:

```text
/admin
/admin/sections
/admin/sections/:key
/admin/screens/:key
```

`GET /admin` renders the admin home. Saved widgets sit in a three-column grid. Compact widgets come first, then larger cards. Each widget loads in its own frame from the section or screen that owns it. `GET /admin/menu` and `GET /admin/sections` render the searchable menu. Typing filters the rows on the page. `?q=` and `type=` still filter on the server. A section is `GET /admin/sections/:key`. There is no surface home section. A section that used to open at the mount root, including one named `root`, stays on that list. A missing or disabled section still returns `404 Not Found` or `403 Forbidden` depending on the failure path.

Page nav back and close keep the caller's anchor. When that anchor is missing, they fall back to the mount path, which is the search page.

There are no catch-all routes.

### Frame endpoints

Screens load their chart, table, row count, and widgets through Turbo Frames, so the engine also routes the endpoints those frames fetch:

```text
/admin/screens/:key/chart
/admin/screens/:key/table
/admin/screens/:key/table_count
/admin/screens/:screen_key/widgets/:widget_key
/admin/sections/:section_key/widgets/:widget_key
```

These answer with a bare partial and no layout, because Turbo splices the response into a frame on a page that is already rendered. Loading one as a whole page — typing the URL, opening a bookmark, refreshing, or opening a frame in a new tab — redirects to the screen or section page that owns the frame, carrying the query string across so sort, filters, page, and columns are preserved.

The engine treats a request as a page load when the browser sends `Sec-Fetch-Dest: document`, which happens only for top-level navigation. Turbo Frame loads, XHR, and server-side requests never set it, so anything fetching these endpoints programmatically keeps receiving the partial.

## How admin screens are assembled

The engine is driven by three definition types:

- `RecordingStudioAdmin::Screen`: a detailed page with a query, main filters, chart, table, summary, and referenced standalone widgets.
- `RecordingStudioAdmin::Section`: a summary page with links plus a collection of standalone widgets referenced by key.
- `RecordingStudioAdmin::Widget`: a reusable card definition rendered either inside screens or sections.

The runtime flow is:

1. The controller builds a `RecordingStudioAdmin::Context` from request params, the current actor, route helpers, and view context.
2. The engine resolves the current surface, authenticates the request, and resolves the current access recording.
3. A resolver (`resolve_screen`, `resolve_section`, `resolve_widget`, or `resolve_sections`) turns the code definition into structured result objects.
4. FlatPack-based views render those result objects.

This means host apps own the query logic and admin information architecture in Ruby, while the engine owns routing, authorization checks, resolver orchestration, and rendering.

A host or addon page can reuse that same screen definition without the `/admin` mount. `RecordingStudioAdmin::InlineScreen` builds context from the host actor and recording, handles Turbo frames on `request.path`, and `render_recording_studio_admin_screen` draws the body inside the host template.

## Access, enablement, and section ownership

The refactored engine keeps three separate concerns apart:

- access recording: which `RecordingStudio::Recording` gates use of the mounted admin UI
- enabled admin sections: which registered sections should appear for the current recording's recordable type
- section recordable: the optional RecordingStudio-backed object created or resolved after a section page is opened
- blast radius: how widely a definition is allowed to read or mutate data once the actor is authorized

Those concerns often point at related data, but they are not interchangeable.

Use `blast_radius` to mark definitions whose data exposure or mutations extend beyond the current access recording:

```ruby
class UsersScreen < RecordingStudioAdmin::Screen
  key "users"
  blast_radius :site
end

class WorkspaceStats < RecordingStudioAdmin::Screen
  key "workspace_stats"
  blast_radius :root
end
```

`blast_radius :site` definitions resolve only when the current access recording is the admin root and the current actor is an authorized admin:

```ruby
RecordingStudioAccessible.configure do |config|
  config.admin_root_resolver = lambda do |context: nil|
    admin_root = AdminRoot.find_by(name: "Admin")
    next unless admin_root

    RecordingStudio::Recording.kept.find_by(recordable: admin_root)
  end
end
```

`RecordingStudioAccessible.admin_root(context:)` returns that kept root recording, or nil. `RecordingStudioAccessible.admin?(actor:, role: :view, context:)` is true when the actor holds the role on that root. Both fail closed. The `context:` keyword is optional. Pass the admin context when the resolver needs the current request.

Every admin screen and action still requires `RecordingStudioAccessible.authorized?` for `config.required_access_role` (default `:view`) on the access recording. A missing access recording, a missing admin root, or a denied actor is `403 Forbidden`.

Supported values are `:recording`, `:root`, and `:site`; the default is `:recording`. Nested widgets and admin actions cannot resolve with a wider blast radius than their containing section, screen, or resource.

## Definitions and resolvers

Sections, screens, widgets, filters, charts, and tables are code-defined. Controllers and views consume structured resolver results; they do not own query or rendering logic.

```ruby
RecordingStudioAdmin.register_screen(ApiRequestsScreen)
RecordingStudioAdmin.register_section(AdminRootSection)

RecordingStudioAdmin.resolve_screen(key: "api_requests", context: context)
RecordingStudioAdmin.resolve_section(key: "root", context: context)
RecordingStudioAdmin.resolve_widget(key: "widgets.api_requests.activity_last_24_hours", context: context)
```

Registries are idempotent for the same key/class pair and raise conflicts for different definitions with the same key. A registered link is the exception: registering the same key again replaces the link.

```ruby
RecordingStudioAdmin.register_link(
  :status,
  label: "Status",
  description: "See whether the site is up",
  icon: :signal,
  group: "Outside",
  path: "/status"
)

RecordingStudioAdmin.register_link(
  :docs,
  label: "Docs",
  path: ->(context) { context.controller.main_app.docs_path },
  visible_if: ->(context) { context.current_actor.present? }
)
```

`path` is a String or a lambda. A lambda is called with no arguments, with the admin context, or with the context and the controller. `visible_if` takes the admin context. Omit it and any authorized admin sees the link. `visible_if` only hides the link in the admin home and in search. It does not protect the page the path opens. Every engine page still requires an authorized admin.

Availability APIs use the current recording plus section-enablement rules to decide what should appear in navigation or search. Links are not limited to enabled sections. Pass `include: %i[sections screens links]` to get them. A link item carries the label as its title, the description as its subtitle, the icon, the group, the resolved url, and search text built from the label, description, and group. A `parent:` filter leaves links out.

```ruby
RecordingStudioAdmin.available_sections(context: context, recording: recording, placement: :root)
RecordingStudioAdmin.available_admin_items(
  context: context,
  recording: recording,
  placement: :descendant,
  parent: "root",
  include: %i[sections screens links]
)
RecordingStudioAdmin.enabled_admin_section_keys(recording: recording, context: context)
```

For an end-to-end reference, use the dummy app admin definition folders under `test/dummy/app/admin` plus the initializer at `test/dummy/config/initializers/recording_studio_admin.rb`. They show:

- a top-level manifest that reloads definition files plus per-capability `register!` methods
- multiple screen definitions with charts, table filters, row actions, and widgets
- screen charts and tables split into per-screen `chart.rb` and `table.rb` files
- referenced standalone widgets split into per-screen `widgets/*.rb` files
- section definitions that reference standalone widgets
- `recordable` declarations for section-backed RecordingStudio objects
- safe registration from `Rails.application.config.to_prepare`

## Sections, screens, and widgets

Sections are summary pages that define titles, subtitles, FlatPack button links, and widgets. They do not own screens directly.

When you include a widget in a section, you can set a display-level `view_variant` without changing the widget definition itself:

```ruby
class ApiCallsAdminSection < RecordingStudioAdmin::Section
  key "api_calls"

  widget "widgets.api_requests.activity_last_24_hours", view_variant: :compact
end
```

Supported section widget view variants are `:card` and `:compact`.

Screen widgets use the same two variants. Omit `view_variant` and the screen renders the widget compact. Pass `:card` for the full card. Compact widgets sit in one carousel. Card widgets sit in a second carousel on the same screen. Each row shows 1 widget on a phone, 2 on a tablet, and 3 on a desktop, and the next widget peeks in when the row has more than one. The screen page, the async widget frame, and the widget endpoint accept `card` and `compact`. Any other value renders compact.

```ruby
class UserActivityScreen < RecordingStudioAdmin::Screen
  key "user_activity"

  widget "widgets.user_activity.active_users", view_variant: :card
  widget "widgets.user_activity.total_activities"
end
```

Sections can also override widget presentation or period params at the usage site without changing the shared widget definition:

```ruby
widget "widgets.api_requests.activity_last_24_hours",
       view_variant: :compact,
       title: "Request volume",
       chart_type: :bar,
       chart_options: { height: 180 },
       params: { duration: 7.days, group_by: :day }
```

A `link_to` override directs the widget to a different admin page than the widget's default:

```ruby
widget "widgets.most_common_errors.error_distribution_chart",
       link_to: ->(context) { AdminScreens::Base.widget_link_path(context, screen_key: "api_errors", preset_key: :this_week) }
```

Use those overrides when a section needs a smaller or differently grouped version of a standalone widget.

A section page shows Accessible avatars and + Access in the page nav. Hide both on one section with `access_avatars false`. Sections that omit it keep them.

```ruby
class TermsSection < RecordingStudioAdmin::Section
  key "terms"
  title "Terms"
  access_avatars false
end
```

Sections can also declare an optional RecordingStudio-backed recordable. This keeps section enablement, the admin UI route, and access control separate: `recording_studio_admin_sections` decides whether a recordable type exposes a section, `/admin/sections/:key` renders the section page, and the engine checks the mandatory current context access recording before creating or resolving the section's backing `recordable` and `recording`.

```ruby
class ApiCallsAdminSection < RecordingStudioAdmin::Section
  key "api_calls"
  title "API calls"

  recordable ApiCallsAdminArea,
             find_or_create_by: -> { { key: "api_calls" } },
             parent: -> { AdminRoot.find_or_create_by!(name: "Admin") }
end
```

The backing class is app-owned or supplied by a third-party gem and must be a configured RecordingStudio recordable:

```ruby
class ApiCallsAdminArea < ApplicationRecord
  include RecordingStudio::Recordable

  recording_studio_recordable label: "API calls admin", root: false, allowed_parent_types: [ "AdminRoot" ]
  RecordingStudio.enable_capability(:accessible, on: self)
end
```

Add that model to the host app's `RecordingStudio.configure` `recordable_types` list. Third-party generators should create the backing model, migration, section class, and initializer registration, then let the host app enable that section on the recordable types where it should appear.

Reusable gems should define sections and screens without assuming a host-app parent. The host app owns placement through `recording_studio_admin_sections`, while definitions can limit whether they appear for root recordings, descendant recordings, or both:

```ruby
class TeamSection < RecordingStudioAdmin::Section
  key "team"
  title "Team"
  availability_scope :descendant
end

class UsersScreen < RecordingStudioAdmin::Screen
  key "users"
  title "Users"
  availability_scope :descendant
end

class Workspace < ApplicationRecord
  include RecordingStudioAdmin::AllowsAdminSections

  recording_studio_admin_sections do
    section :team
  end
end
```

Screens define detailed pages with main filters, charts, table filters, sortable/paginated tables, and widgets exposed to sections.

Every screen resolves a default summary from its filtered query relation:

- metric: count of records matching the active chart/table filters
- change: percent change against the previous equivalent date range when a date range filter is present
- period: label for the active date range

Customize the summary when the default label or trend semantics need to differ:

```ruby
summary do
  label "Total errors"
  change_good_when :down
end
```

Screens can hide individual summary parts:

```ruby
summary do
  hide_metric
  hide_change
  hide_period
end
```

Widgets support four rendered types:

- `number`: numeric summary cards with `value` and optional `change`
- `list`: list cards with `items`
- `chart`: embedded charts with `chart_type`, `series`, and optional `chart_options`

Charts hide the background grid. A widget draws it again with `chart_options: { grid: { show: true } }`. A screen chart passes that same hash to `options`. Host options are deep-merged last.
- `progress`: progress bars with metadata-backed `progress_value`, optional `progress_max`, and optional `progress_label`

Chart series label the horizontal axis with `RecordingStudioAdmin::DateAxisLabels.call`. Pass the bucket times in order. The helper returns one string per time, in that same order.

```ruby
RecordingStudioAdmin::DateAxisLabels.call(
  [Time.zone.local(2026, 11, 12), Time.zone.local(2026, 11, 13)],
  bucket: :day
)
# => ["Nov 12", "Nov 13"]
```

`bucket` also accepts `:hour`, `:week`, `:month`, and `:year`. For a week tooltip, pass `form: :tooltip`. That returns `Week of Nov 12` when the axis label is `Nov 12`. Hour, month, and year ignore `form` and return the axis label.

A full hour chart keeps one label per hour on the point and shows round hours on the axis. The first visible tick of a day includes the day, as in `Nov 7 12am`, then `12pm`, then `Nov 8 12am`.

`number` and `chart` widgets can set `change_good_when` to control trend semantics:

- `:up` (default): positive change is styled as good
- `:down`: negative change is styled as good (useful for churn or error rates)
- `:neutral`: change text is always styled neutral

Widgets can also call `hide_metric`, `hide_change`, or `hide_period` to suppress those header fields.

Widget field semantics stay separate:

- `subtitle` is descriptive copy
- `description` remains the full-card title tooltip
- `info` is optional contextual help rendered behind an information icon tooltip; it accepts a static value or a block evaluated with the widget context
- `metadata[:period_label]` is the reporting window
- `metadata[:unit_label]` is the metric unit, shown as small muted text beside the value
- `metadata[:unit_prefix]` is placed before a numeric metric. A symbol key and a string key both work. `$` with `3432.5` shows as `$3.4K` on a compact card, and the tooltip shows `$3,432.5`. A negative value keeps the minus sign in front of the prefix, as in `-$3.4K`. A string value is shown as written. A number under 1,000 stays full, as in `$12`. The prefix and the unit can both be set. A full-size card shows the prefix on the value and the unit beside it.
- `progress` widgets use metadata keys such as `:progress_value`, `:progress_max`, `:progress_label`, and `:progress_variant`

Compact widget cards abbreviate large numeric metric values so they fit in the card header, for example `23635.64`
renders as `23.6K`. The exact formatted value remains available from the metric tooltip. `unit_prefix` is included in the abbreviated value and in that tooltip.

List widgets accept `items`, while progress widgets require `metadata[:progress_value]` and optionally `metadata[:progress_max]`.

Legacy `stat` widget definitions are normalized to `number` for compatibility.

Widget keys are explicit standalone keys:

```text
widgets.api_requests.activity_last_24_hours
widgets.api_errors.recent_failures
```

Use sections for overview and navigation. Use screens for the full analytical surface. Keep business queries in screen definitions or extracted app services instead of controllers or ERB.

## Filters and table safety

Main filters apply to chart and table queries. Table filters apply only to table results.

Built-in filters include:

- date range
- group by (`hour`, `day`, `week`, `month`, `year`)

Screen filters display inline when there are fewer than three filters. Screens with three or more main and table
filters use a FlatPack modal by default. Override that behavior in the screen definition when needed:

```ruby
filter_presentation :inline # also supports :modal and :auto (the default)
```

To keep the leading filters visible while placing the remaining filters in the FlatPack modal, nominate an
`inline_count`. Filters retain their declaration order, and each form preserves the other form's active values:

```ruby
filter_presentation :modal, inline_count: 2
```

Those inline filters and the Filters button render in one `FlatPack::OverflowRow`. The row does not wrap. It scrolls sideways, hides the scrollbar, and fades the trailing edge when another filter is off-screen. Below the `md` breakpoint each inline field uses `min-w-48`. From `md` up it uses `min-w-64`.

Pass `label:` when the humanized key is the wrong field name. A string is used as written. A symbol or a dotted string is translated, and the humanized key is the fallback. A callable can read the context.

```ruby
filter :person, label: "Who"
filter :owner, label: :owner_label
filter :owner, label: ->(context) { context.params[:who].presence || "Who" }
```

A screen can list recordings under the current access recording. Name the allowed recordable types. The query reads `context.scoped_recordings`. With nothing picked, that is the access recording plus everything kept under it. `context.scoped_screen_path` adds `recordable_type` on the existing screen path and leaves `scope` and `reach` out. `scope` stays the Root Switchable param.

```ruby
scopeable recordable_types: %w[PressKit Image]
filter :press_kit, type: :within, label: "Press kit", recordable_type: "PressKit",
       name: ->(recording) { recording.recordable.name },
       all_label: "All press kits"
filter :recordable_type, label: "Kind"
query { |context| context.scoped_recordings }

url: ->(context) { context.scoped_screen_path(:downloads, recordable_type: "Image") }
```

`:within` choices come from one catalog. A row must match the filter's recordable type, sit in the kept access subtree, and be allowed for the current actor. The blank option is All. `all_label:` replaces the default "All press kits" text. `name:` sets the item label. A blank param and an unknown id are ignored. Trashed rows, and kept rows under a trashed ancestor, are left out. `config.within_search_threshold` defaults to 20. Above that, the select searches `GET screens/:key/filters/:filter_key/options`. `config.max_scoped_recordings` defaults to `5_000`. See [docs/UPGRADING.md](docs/UPGRADING.md#upgrading-to-2120).

`column:` chooses which column those catalog ids match. It defaults to `id`, which is the right column when the screen lists recordings.

```ruby
filter :press_kit, type: :within, recordable_type: "PressKit", column: :recording_id
```

`column:` is a Symbol or a String. An unknown id, or an id outside the catalog, is ignored. Several `:within` filters intersect. The column is used for the table, the summary, and the previous-period count. Omit `column:` when the screen lists recordings. `WithinCatalog.narrow` matches the recordings relation on `id`. Recording Studio Downloadable can pass `column: :recording_id` and delete its `WithinLogFilter` prepend. The prepend keeps working until then.

Select filters pass FlatPack select search options through to the component. Use `searchable`, `search_mode`,
`search_param`, and `search_endpoint` with a declared `values` or `options` collection:

```ruby
filter :status,
       options: -> { ApiRequest.distinct.order(:status).pluck(:status) },
       searchable: true,
       search_mode: :remote,
       search_param: :query,
       search_endpoint: "/admin/filter-options/statuses"

# Positional one-arg callables receive the request Context (controller, current_actor).
# Positional zero-arg callables keep working unchanged. Other arities unchanged.
filter :workspace_status,
       options: lambda { |context|
         root = context.controller.current_root_recording
         ApiRequest.where(workspace_id: root.id).distinct.order(:status).pluck(:status)
       }
```

Pass `blank_label:` when the empty option should read something other than a humanized blank. `humanize_options: false` keeps labels as written (`queued_root` stays `queued_root`). Both are opt-in. Omit them and the select still humanizes labels and uses the All placeholder.

```ruby
filter :root_type,
       options: -> { [""] + Root.distinct.order(:type).pluck(:type) },
       blank_label: "All roots",
       humanize_options: false
```

Pass `default:` to preselect a value when the param is missing. The default is used as a string when it is one of the options, or when the filter has no allow list. All still submits a blank param and lists every row. An unknown default is ignored. Omit `default:` and a missing param still means all.

```ruby
filter :status,
       options: %w[open closed],
       default: "open"
```

Pass `skip_if:` when a filter should step aside. The lambda receives the screen context. `filter_value` is the normalized value of any filter on that screen, so the lambda can see that another filter is on. A true result leaves this filter out of the table, the summary, the previous-period comparison, and async widget frames. The control still renders. Omit `skip_if` and the filter applies.

```ruby
filter :date_range, field: :completed_at, default: :last_4_weeks,
       skip_if: ->(context) { context.filter_value(:stuck).to_s == "1" }
```

Widget-oriented helper methods on `RecordingStudioAdmin::Context` let sections reference standalone widgets while preserving date semantics:

```ruby
context.widget_period_label(default_preset_key: :this_week)
context.widget_time_range(default_preset_key: :this_week)
context.widget_filter_params(default_preset_key: :this_week, preset_param: :date_range_preset)
```

The same context object also owns route helper fallbacks, availability helpers, the current surface, and access recording resolution. Keeping links and widget params on `RecordingStudioAdmin::Context` avoids hard-coded mount paths in definitions.

Availability helpers also live on the context, which keeps view and controller code aligned with the current access recording by default:

```ruby
context.available_admin_sections(placement: :root)
context.available_admin_items(placement: :all, include: %i[sections screens links])
context.available_admin_widgets(placement: :root, include: :section_widgets)
```

`available_admin_widgets` returns metadata for widgets exposed by available sections or their linked screens. It does
not resolve widget values, list items, rows, or chart series, so it can answer which widgets are available without
running dashboard queries.

Engine screens set the page heading with `content_for :title` and `content_for :subtitle`. The default layout renders that heading once. Back and close go through `recording_studio_admin_page_heading`, which calls `flat_pack_page_nav` with `with_back` and `with_close`. Section links and screen buttons register with `register_page_nav`. Custom markup, such as access avatars, uses `recording_studio_page_nav_right`.

Mounted controllers also expose helper methods for safe navigation back to host-app pages:

```ruby
preserve_anchor_url(section.url)
page_nav_anchor_url(default: "/")
widget_link_url(widget.link_to)
```

Widget rendering helpers accept resolved widgets, so custom controllers can reuse the visual widget views without
inheriting from the admin controller:

```ruby
widget = RecordingStudioAdmin.resolve_widget(key: "widgets.api_requests.api_activity", context: context)
render_recording_studio_widget(widget)
render_recording_studio_widget_body(widget)
render_recording_studio_chart_widget(widget)
```

Include `RecordingStudioAdmin::WidgetRenderingHelper` in custom controllers that need these helpers outside the mounted
admin engine. Resolving registered widgets still uses the normal admin context and authorization rules; the rendering
helpers only handle presentation.

Table sorting is restricted to declared sortable columns and directions are limited to `asc` or `desc`.

## Query and table metadata

Resolver results expose structured metadata for future non-HTML consumers:

- `context.query_result`: main-filtered relation count and percent-change fields
- `context.table_result`: rows, total count, page, per-page, total pages, sort, and direction

Formatting belongs in FlatPack views/components, not in definition objects.

## FlatPack UI

All shipped rendering uses FlatPack components. Wrapper views may compose FlatPack, but this gem does not provide a separate UI system.

### Interface text

Static chrome in the gem's own views (PageNav defaults, admin home copy,
filter/table controls, widget More/info labels), sections search group
headings, and screen date-preset labels passed to Stimulus ship as English
Rails I18n keys under `recording_studio.admin` in `config/locales/en.yml`.
Hosts can override those keys. Titles, subtitles, link labels, and export
button text passed through the admin DSL or `content_for` stay caller-owned.
`Period::QUICK_PRESET_LABELS` and other public return values stay English;
translation happens at the render site. There is no dependency on
`recording_studio_internationalization`.

### Admin menu in a modal

`GET /admin/menu` and `GET /admin/sections` stay full pages. The same menu can open inside a FlatPack modal. The admin home **Menu** button opens that modal. Searching there filters the list in place and does not change the address of the page underneath. Choosing a row leaves the modal and opens that screen. Give the modal a fixed body height and top alignment so the dialog stays put while the list gets shorter. The body scrolls inside that height.

One navigable modal per menu. FlatPack loads `src` into a frame named `<id>-screen` and expects `FlatPack::Modal::Screen` back. The menu does that when the request asks for that frame. `GET /admin` is the widget home, so a menu modal uses `src: "/admin/menu"`.

```erb
<%= render FlatPack::Button::Component.new(text: "Admin menu", data: { modal_id: "admin-menu" }) %>

<%= render FlatPack::Modal::Component.new(
  id: "admin-menu",
  title: "Admin",
  size: :lg,
  align: :start,
  body_height_mode: :fixed,
  body_height: "min(65vh, 36rem)",
  navigable: true,
  src: "/admin/menu"
) %>
```

A plain modal can load the `admin-home` frame instead. Put `target: "_top"` on that frame so a row still opens the full page. Use one `admin-home` frame on the page. Search stays inside it.

```erb
<%= render FlatPack::Button::Component.new(text: "Framed menu", data: { modal_id: "admin-menu-frame" }) %>

<%= render FlatPack::Modal::Component.new(
  id: "admin-menu-frame",
  title: "Admin",
  size: :lg,
  align: :start,
  body_height_mode: :fixed,
  body_height: "min(65vh, 36rem)"
) do |modal| %>
  <% modal.body do %>
    <%= turbo_frame_tag "admin-home", src: "/admin/menu", target: "_top", loading: :lazy %>
  <% end %>
<% end %>
```

The dummy home has both: **Admin menu** and **Framed menu**, next to the full admin pages in the sidebar. The mounted admin home uses the same navigable modal from **Menu**.

## Generators

Install the engine:

```bash
bin/rails generate recording_studio_admin:install
```

Generate optional host-app admin root scaffolding:

```bash
bin/rails generate recording_studio_admin:admin_root
```

The admin root generator creates editable app-owned files including `Admin::BaseController`, `AdminRoot`, `AdminAuditLog`, admin views, layout, and `admin_roots` plus `admin_audit_logs` migrations. Generated `Admin::BaseController` includes `RecordingStudio::ControllerLayout` and uses `recording_studio_layout { RecordingStudioAdmin.configuration.layout }`. The install initializer leaves `config.layout` unset so core's Default Layout applies. It also enables the built-in `admin_activity_logs` section so the gem-owned Admin activity logs screen appears for the generated admin root. The Actor column on that screen shows the actor's name or email when the actor record is still present, and falls back to `Type #id` when it is not.

Admin registers `AdminAuditLog` with RecordingStudioLogs as an unpartitioned, indefinite raw log (`partition_interval: nil`, `root_column: :root_recording_id`). Existing rows stay in `admin_audit_logs`. The table is not copied or partitioned. There is no summary table and no `aggregate` call. Actor, IP, user agent, request id, and error text stay off the aggregatable allowlist.

`config.logs_retention` defaults to `:indefinite`. Registration always uses `:indefinite`. RecordingStudioLogs does not clean a log with no summaries, so a finite window would sit at "Cleanup waiting". Do not schedule Logs partition or retention jobs for this table. Existing hosts run `bin/rails generate recording_studio_admin:logs` after `recording_studio_logs:migrations` to add `root_recording_id` only.

## Tests

`bundle exec rake test` runs the gem suite. `bundle exec rake test:all` runs the gem suite and the dummy app suite, collates SimpleCov with branch coverage, and fails when line coverage is below 94%. The report covers `app/` and `lib/`, including Ruby files neither suite loaded.

## Documentation map

- This README: setup, screens, configuration, and dummy app
- Install generator notes: `lib/generators/recording_studio_admin/install/INSTALL.md`
- Upgrade notes: [docs/UPGRADING.md](docs/UPGRADING.md)
- Cloud Agent boot: [Cursor skills in Cloud Agents](docs/cursor-skills.md)

## Dummy app

Dummy credentials (`test/dummy/config/credentials.yml.enc`) are encrypted with the shared RecordingStudio_* development master key. Set `RAILS_MASTER_KEY` or put that key in `test/dummy/config/master.key` (gitignored). Keep the encrypted file; do not generate a per-repo dummy key.

The dummy home opens the same admin menu in a modal. **Admin menu** is a FlatPack navigable modal. **Framed menu** is a plain modal whose body is the `admin-home` Turbo Frame. The sidebar **Mounted admin** link is still the full page.

The dummy app mounts `RecordingStudioAdmin::Engine` at `/admin`, registers a root summary section, and demonstrates five screens:

- API Requests
- API Errors
- Admin Activity Logs
- Users
- Background Jobs

Seed data supports date filters, group-by charts, sorting, pagination, and summary widgets.

The dummy pins RecordingStudio `v7.17.0` (`~> 7.8`), Flatpack `v0.5.42` (`~> 0.5`), Accessible `v0.71.0` (`~> 0.71`), Logs `v0.10.0` (`~> 0.10`), Metrics `v0.12.0` (`~> 0.12`), Trashable `v1.4.0` (`~> 1.3`), Orderable `v0.13.0` (`~> 0.12`), and Exportable `v0.8.1` (`~> 0.8`). Root switchable is `v0.23.0` (`~> 0.23`) with Cache `v0.11.0` (`~> 0.11`). Access `role` is a string (`view`, `edit`, `admin`). Seeds and tests grant through `RecordingStudioAccessible.bootstrap_owner_access!` and `grant_access`; they do not write `RecordingStudio::Access` rows directly.

## Cloud Agent boot

Cloud Agent Builds run `.cursor/install.sh`, then `.cursor/fetch-skills.sh`.
The install hook provisions a cold image. On a warm snapshot it skips apt,
ruby-build, db:prepare, and tailwind when Ruby, bundle, and Postgres are
already usable. If `RAILS_MASTER_KEY` is set, `install.sh` writes gitignored
`test/dummy/config/master.key` so dummy credentials decrypt. Fetch-skills
always runs last. `.cursor/start.sh` starts PostgreSQL on each boot. Rebuild
with Draft off to load a new pack. See
[Cursor skills in Cloud Agents](docs/cursor-skills.md).

## Future API readiness

`RecordingStudioApi` integration is intentionally not implemented in v1. Resolver APIs return structured objects so a future API layer can call `RecordingStudioAdmin.resolve_screen`, `resolve_section`, and `resolve_widget` without rendering HTML.
