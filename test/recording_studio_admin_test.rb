# frozen_string_literal: true

require "test_helper"

class RecordingStudioAdminTest < Minitest::Test
  def test_version_matches_the_current_release
    verbose = $VERBOSE
    $VERBOSE = nil
    load File.expand_path("../lib/recording_studio_admin/version.rb", __dir__)
    $VERBOSE = verbose

    assert_equal "2.35.0", ::RecordingStudioAdmin::VERSION
  end

  def test_gemspec_pins_recording_studio_logs
    root = File.expand_path("..", __dir__)
    gemspec = File.read(File.join(root, "recording_studio_admin.gemspec"))

    assert_includes gemspec, '"recording_studio_logs", ">= 0.4.1", "< 2.0"'
    gemfile = File.read(File.join(root, "Gemfile"))
    dummy_gemfile = File.read(File.join(root, "test/dummy/Gemfile"))

    assert_includes gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                             'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                             'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_logs", "~> 0.10", ' \
                                   'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"'
    assert_includes dummy_gemfile, 'gem "recording_studio_metrics", "~> 0.12", ' \
                                   'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"'
  end

  def test_lockfiles_match_the_current_release
    root = File.expand_path("..", __dir__)
    version = ::RecordingStudioAdmin::VERSION

    %w[Gemfile.lock test/dummy/Gemfile.lock].each do |relative|
      lockfile = File.read(File.join(root, relative))
      assert_includes lockfile, "recording_studio_admin (#{version})", relative
    end
  end

  def test_dummy_lockfile_closes_current_gem_advisories
    lockfile = File.read(File.expand_path("../test/dummy/Gemfile.lock", __dir__))
    specs = lockfile.split(/^PLATFORMS$/, 2).first

    {
      "puma" => "8.2.1",
      "net-ssh" => "7.3.10",
      "brakeman" => "8.1.1"
    }.each do |gem_name, version|
      assert_equal version, specs[/^    #{Regexp.escape(gem_name)} \(([^)]+)\)$/, 1], gem_name
    end

    ruby_version = File.read(File.expand_path("../test/dummy/.ruby-version", __dir__)).strip
    assert_equal "3.3.14", ruby_version
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioAdmin::Engine
  end

  def test_public_registry_api_exists
    assert_respond_to RecordingStudioAdmin, :register_screen
    assert_respond_to RecordingStudioAdmin, :register_section
    assert_respond_to RecordingStudioAdmin, :register_link
    assert_respond_to RecordingStudioAdmin, :resolve_screen
    assert_respond_to RecordingStudioAdmin, :resolve_widget
    assert_respond_to RecordingStudioAdmin, :available_widgets
  end
end
