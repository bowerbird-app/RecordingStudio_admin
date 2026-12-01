# frozen_string_literal: true

require "test_helper"

class SectionAccessAvatarsTest < Minitest::Test
  def setup
    @original_registry = RecordingStudioAdmin.instance_variable_get(:@registry)
    @original_admin_sections_resolver = RecordingStudioAdmin.configuration.admin_sections_resolver
    RecordingStudioAdmin.instance_variable_set(:@registry, RecordingStudioAdmin::Registry.new)
    RecordingStudioAdmin.configuration.admin_sections_resolver = nil
  end

  def teardown
    RecordingStudioAdmin.instance_variable_set(:@registry, @original_registry)
    RecordingStudioAdmin.configuration.admin_sections_resolver = @original_admin_sections_resolver
  end

  def test_resolved_section_shows_access_avatars_by_default
    register_section("shown", "Shown")

    section = resolve("shown")

    assert_equal true, section.access_avatars
  end

  def test_resolved_section_hides_access_avatars_when_set_false
    register_section("hidden-avatars", "Hidden avatars") do
      access_avatars false
    end

    section = resolve("hidden-avatars")

    assert_equal false, section.access_avatars
  end

  def test_section_access_avatars_rejects_unknown_values
    error = assert_raises(RecordingStudioAdmin::InvalidDefinition) do
      register_section("bad-avatars", "Bad avatars") do
        access_avatars :sometimes
      end
    end

    assert_includes error.message, "unsupported value"
  end

  private

  def register_section(key, title, &)
    section = Class.new(RecordingStudioAdmin::Section)
    section.key(key)
    section.title(title)
    section.class_eval(&) if block_given?
    RecordingStudioAdmin.register_section(section)
    section
  end

  def resolve(key)
    recording = Object.new
    controller = Class.new do
      define_method(:recording_studio_admin_access_recording) { recording }
    end.new
    context = RecordingStudioAdmin::Context.new(current_actor: :actor, controller: controller)

    with_singleton_stub(RecordingStudioAccessible, :authorized?, true) do
      RecordingStudioAdmin.resolve_section(key: key, context: context)
    end
  end
end
