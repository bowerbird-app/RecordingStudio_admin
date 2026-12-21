# frozen_string_literal: true

require_relative "screen_export_helpers"

module RecordingStudioAdmin
  module ScreenRequestHelpers
    extend ActiveSupport::Concern
    include RecordingStudioAdmin::ScreenExportHelpers

    included do
      helper_method :page_nav_anchor_url, :preserve_anchor_url, :widget_link_url,
                    :recording_studio_admin_screen_region_path, :recording_studio_admin_inline_screen?
    end

    def recording_studio_admin_inline_screen?
      false
    end

    def page_nav_anchor_url(default: nil)
      safe_url = RecordingStudioAdmin::UrlSafety.safe_href(params[:anchor_url], allow_external: true)
      return default if safe_url.blank? || safe_url == "#"

      safe_url
    end

    def preserve_anchor_url(url)
      safe_url = RecordingStudioAdmin::UrlSafety.safe_href(url)
      anchor_url = page_nav_anchor_url

      return safe_url if safe_url.blank? || anchor_url.blank? || anchor_url == "#"
      return safe_url unless safe_url.start_with?("/")

      uri = URI.parse(safe_url)
      uri.query = Rack::Utils.parse_nested_query(uri.query).reverse_merge("anchor_url" => anchor_url).to_query.presence
      uri.to_s
    rescue URI::InvalidURIError
      "#"
    end

    def widget_link_url(url)
      return if url.blank?

      safe_url = preserve_anchor_url(url)
      return if widget_link_points_to_current_page?(safe_url)

      safe_url
    end

    def recording_studio_admin_screen_region_path(key, region, query: request.query_parameters)
      path = recording_studio_admin_screen_region_base_path(key, region)
      query_hash = query.respond_to?(:to_unsafe_h) ? query.to_unsafe_h : query.to_h
      query_string = query_hash.compact.to_query
      return path if query_string.blank?

      "#{path}?#{query_string}"
    end

    private

    def recording_studio_admin_screen_region_base_path(key, region)
      return request.path if recording_studio_admin_inline_screen?

      base_path = recording_studio_admin_context.admin_screen_path(key)
      case region.to_sym
      when :chart then "#{base_path}/chart"
      when :table then "#{base_path}/table"
      when :table_count then "#{base_path}/table_count"
      else base_path
      end
    end

    def widget_link_points_to_current_page?(url)
      return false if url.blank? || url == "#" || !url.start_with?("/")

      target_path, target_query = normalized_relative_url_parts(url)

      target_path == request.path && target_query == normalized_query_hash(request.query_string)
    rescue URI::InvalidURIError
      false
    end

    def normalized_relative_url_parts(url)
      uri = URI.parse(url)
      [uri.path, normalized_query_hash(uri.query)]
    end

    def normalized_query_hash(query_string)
      Rack::Utils.parse_nested_query(query_string).except("anchor_url")
    end
  end
end
