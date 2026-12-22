# frozen_string_literal: true

require "bundler/gem_tasks"
require "rake/testtask"

DUMMY_TEST_FILES = [
  File.expand_path("test/controllers/docs_controller_test.rb", __dir__),
  File.expand_path("test/recording_studio_v3_test.rb", __dir__)
].freeze
DUMMY_GEMFILE = File.expand_path("test/dummy/Gemfile", __dir__)
DUMMY_APP_ROOT = File.expand_path("test/dummy", __dir__)
DUMMY_APP_TEST_FILES = %w[
  test/credentials_test.rb
  test/cursor_boot_files_test.rb
  test/admin_screens_base_distinct_date_series_test.rb
  test/within_filter_column_test.rb
  test/integration/admin_i18n_boot_order_host_override_test.rb
  test/integration/admin_i18n_host_override_test.rb
  test/integration/admin_i18n_render_test.rb
  test/integration/admin_layout_width_consistency_test.rb
  test/integration/admin_resource_crud_test.rb
  test/integration/admin_audit_logs_registration_test.rb
  test/integration/admin_csrf_test.rb
  test/integration/admin_home_links_test.rb
  test/integration/admin_home_search_test.rb
  test/integration/admin_home_widgets_test.rb
  test/integration/admin_section_rendering_test.rb
  test/integration/page_nav_button_group_test.rb
  test/integration/section_access_avatars_test.rb
  test/integration/dummy_access_enforcement_test.rb
  test/integration/exportable_current_actor_test.rb
  test/integration/filter_fields_render_test.rb
  test/integration/widget_unit_prefix_test.rb
  test/integration/filter_allowed_values_context_test.rb
  test/integration/filter_allowed_values_normalize_compat_test.rb
  test/integration/recording_studio_v3_template_test.rb
  test/integration/root_switch_dropdown_test.rb
  test/integration/authorize_write_test.rb
  test/integration/stats_root_test.rb
  test/integration/inline_screen_test.rb
  test/integration/scoped_library_screen_test.rb
  test/integration/trashable_active_scope_parity_test.rb
  test/integration/trashable_query_surface_test.rb
  test/integration/generated_admin_templates_test.rb
].freeze
TEST_ROOT = File.expand_path("test", __dir__)
TEST_DATABASE_NAME = "recording_studio_admin_test"
ROOT_TEST_EXCLUSIONS = %w[
  test/controllers/docs_controller_test.rb
  test/dummy/**/*_test.rb
  test/recording_studio_v3_test.rb
].freeze
DUMMY_BUNDLE_CLEARED_ENV = {
  "BUNDLE_APP_CONFIG" => nil,
  "BUNDLE_BIN_PATH" => nil,
  "BUNDLE_GEMFILE" => DUMMY_GEMFILE,
  "BUNDLE_LOCKFILE" => nil,
  "BUNDLER_SETUP" => nil,
  "BUNDLER_VERSION" => nil,
  "RUBYLIB" => nil,
  "RUBYOPT" => nil
}.freeze

def run_command!(env, *command)
  return if Bundler.with_unbundled_env { system(env, *command) }

  raise "Command failed (#{Process.last_status.exitstatus}): #{command.join(' ')}"
end

def bundle_satisfied?(env)
  Bundler.with_unbundled_env { system(env, "bundle", "check", out: File::NULL, err: File::NULL) }
end

def dummy_bundle_env
  dummy_bundle_base_env.merge(DUMMY_BUNDLE_CLEARED_ENV)
end

def dummy_bundle_base_env
  env = dummy_bundle_process_env.merge(dummy_database_env)
  bundle_path = ENV.fetch("BUNDLE_PATH", nil)

  env["BUNDLE_PATH"] = bundle_path if bundle_path.to_s != ""
  env.compact
end

def dummy_bundle_process_env
  {
    "BUNDLE_GEMFILE" => DUMMY_GEMFILE,
    "DATABASE_URL" => ENV.fetch("DATABASE_URL", nil)
  }
end

def dummy_database_env
  {
    "RAILS_ENV" => ENV.fetch("RAILS_ENV", "test"),
    "DB_HOST" => ENV.fetch("DB_HOST", "localhost"),
    "DB_PORT" => ENV.fetch("DB_PORT", "5432"),
    "DB_USER" => ENV.fetch("DB_USER", "postgres"),
    "DB_PASSWORD" => ENV.fetch("DB_PASSWORD", "postgres"),
    "DB_NAME" => dummy_test_database_name,
    "DB_NAME_TEST" => dummy_test_database_name
  }
end

def dummy_test_database_name
  ENV.fetch("DB_NAME_TEST", TEST_DATABASE_NAME)
end

Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.test_files = FileList["test/**/*_test.rb"].exclude(*ROOT_TEST_EXCLUSIONS)
  t.verbose = false
end

def run_dummy_suite
  Dir.chdir(DUMMY_APP_ROOT) do
    env = dummy_bundle_env

    run_command!(env, "bundle", "install") unless bundle_satisfied?(env)
    run_command!(env, "bundle", "exec", "bin/rails", "db:test:prepare")
    run_dummy_app_tests(env)
    run_dummy_gem_tests(env)
  end
end

def run_dummy_app_tests(env)
  DUMMY_APP_TEST_FILES.each do |test_file|
    run_dummy_test(env, "dummy:#{test_file}", "bundle", "exec", "bin/rails", "test", test_file)
  end
end

def run_dummy_gem_tests(env)
  DUMMY_TEST_FILES.each do |test_file|
    run_dummy_test(env, "dummy:#{File.basename(test_file)}", "bundle", "exec", "ruby", "-I#{TEST_ROOT}", test_file)
  end
end

def run_dummy_test(env, command_name, *command)
  run_command!(env.merge("SIMPLECOV_COMMAND_NAME" => command_name), *command)
end

def enforce_merged_coverage
  resultset = File.expand_path("coverage/.resultset.json", __dir__)
  raise "No coverage resultset at #{resultset}. Run the gem and dummy suites first." unless File.file?(resultset)

  run_command!({}, "bundle", "exec", "ruby", "-I#{TEST_ROOT}", File.expand_path("test/coverage_check.rb", __dir__))
end

namespace :test do
  desc "Run dummy app integration tests under the dummy app bundle"
  task(:dummy) { run_dummy_suite }

  desc "Collate gem and dummy coverage and require 94% lines"
  task(:coverage) { enforce_merged_coverage }

  desc "Run gem and dummy app tests, then enforce merged line coverage"
  task :all do
    FileUtils.rm_rf(File.expand_path("coverage", __dir__))
    ENV["SIMPLECOV_COMMAND_NAME"] = "gem"
    Rake::Task["test"].invoke
    Rake::Task["test:dummy"].invoke
    Rake::Task["test:coverage"].invoke
  end
end

namespace :app do
  desc "Run all tests for the gem"
  task test: "test:all"
end

task default: :test
