# frozen_string_literal: true

require "test_helper"

class ScreenPartialPathsTest < Minitest::Test
  SCREENS_DIR = File.expand_path("../app/views/recording_studio_admin/screens", __dir__)
  RENDER_PARTIAL = /render\s+(?:partial:\s*)?["']([^"']+)["']/

  def test_screen_templates_use_engine_prefixed_partials
    Dir.glob(File.join(SCREENS_DIR, "**/*.erb")).each do |path|
      File.readlines(path).each.with_index(1) do |line, number|
        line.scan(RENDER_PARTIAL).flatten.each do |partial|
          next if partial.start_with?("recording_studio_admin/")
          next if partial.match?(/\A[A-Z]/)

          flunk "#{File.basename(path)}:#{number} renders unqualified partial #{partial.inspect}"
        end
      end
    end
  end
end
