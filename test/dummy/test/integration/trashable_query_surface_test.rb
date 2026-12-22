# frozen_string_literal: true

require "test_helper"

# Admin pins Trashable with require: false and loads query-only helpers.
# The full engine must not appear in the dummy host surface.
class TrashableQuerySurfaceTest < ActionDispatch::IntegrationTest
  test "query-only load does not boot Trashable engine side effects" do
    assert defined?(RecordingStudioTrashable), "query helpers module should load"
    assert RecordingStudio::Recording.respond_to?(:kept)
    assert RecordingStudio.respond_to?(:kept_sql)
    refute RecordingStudio::Recording.respond_to?(:recording_studio_trashable_active)
    refute RecordingStudio::Recording.respond_to?(:recording_studio_trashable_including_trashed)
    refute RecordingStudio::Recording.respond_to?(:recording_studio_trashable_kept_sql)
    refute Rails.root.join("config/initializers/recording_studio_trashable_kept_sql.rb").exist?

    refute defined?(RecordingStudioTrashable::Engine),
           "full Trashable engine must not load via Admin query-only require"

    engines = Rails::Engine.subclasses.map(&:name)
    refute_includes engines, "RecordingStudioTrashable::Engine"

    pins = Rails.application.importmap.packages.keys.map(&:to_s)
    refute_includes pins, "controllers/recording_studio_trashable/live_search_controller"

    tags = ApplicationController.helpers.javascript_importmap_tags.to_s
    refute_includes tags, "recording_studio_trashable/live_search_controller"
    refute_includes tags, 'modulepreload" href="/recording_studio_trashable/'

    engine_source = File.read(RecordingStudioAdmin::Engine.root.join("lib/recording_studio_admin/engine.rb"))
    gem_source = File.read(RecordingStudioAdmin::Engine.root.join("lib/recording_studio_admin.rb"))
    assert_includes engine_source, 'require "recording_studio_trashable/query"'
    refute_includes engine_source, "recording_studio/trashable/capabilities"
    refute_includes gem_source, "recording_studio_trashable"

    # Removing a home widget loads the Trashable capability on demand. That must
    # not boot the Trashable engine. A test earlier in this process may already
    # have loaded the capability, so the boot files are the check that matters.
    recording = RecordingStudio::Recording
    if recording.instance_methods.include?(:recording_studio_trashable_trash!)
      refute defined?(RecordingStudioTrashable::Engine)
    else
      caps = RecordingStudio.registered_capabilities
      refute caps.key?(:trashable), "query-only boot must not register :trashable"
      refute caps.key?("trashable")
      refute recording.instance_methods.include?(:recording_studio_trashable_restore!)
      refute recording.instance_methods.include?(:recording_studio_trashable_purge!)
    end

    refute defined?(RecordingStudioTrashable::CopyHelper)

    if defined?(RecordingStudioMetrics) && RecordingStudioMetrics.respond_to?(:registry)
      registry = RecordingStudioMetrics.registry
      names =
        if registry.respond_to?(:keys)
          registry.keys.map(&:to_s)
        elsif registry.respond_to?(:resources)
          Array(registry.resources).map(&:to_s)
        else
          registry.inspect
        end
      refute_match(/\btrash\b/, names.to_s)
    end
  end
end
