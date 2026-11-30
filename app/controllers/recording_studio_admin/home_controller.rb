# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeController < ApplicationController
    helper_method :home_row_subtitle

    def show
      @sections = RecordingStudioAdmin.resolve_sections(context: recording_studio_admin_context)
      @search_query = params[:q].to_s.strip
      @search_type = normalized_search_type(params[:type])
      @admin_items = recording_studio_admin_context.available_admin_items(include: %i[sections screens links])
      @browse_links = browse_links
      @matching_admin_items = ranked_matches
    end

    # A screen row keeps its parent section as the subtitle, in place of a group heading.
    def home_row_subtitle(item)
      return item.subtitle unless screen_with_parent?(item)

      section_title(item.parent_key).presence || item.subtitle
    end

    private

    def normalized_search_type(value)
      normalized = value.to_s.downcase
      return normalized if %w[sections screens links].include?(normalized)

      "all"
    end

    def browse_links
      return [] if @search_query.present?

      @admin_items.select { |item| item.type == :link }
                  .sort_by { |item| [item.title.to_s.downcase, item.key.to_s] }
    end

    def ranked_matches
      return [] if @search_query.blank?

      query = @search_query.downcase
      @admin_items.select { |item| item.search_text.include?(query) && matches_search_type?(item) }
                  .sort_by { |item| [match_rank(item, query), item.title.to_s.downcase, item.key.to_s] }
    end

    def matches_search_type?(item)
      return true if @search_type == "all"

      item.type.to_s.pluralize == @search_type
    end

    def match_rank(item, query)
      title = item.title.to_s.downcase
      return 0 if title == query
      return 1 if title.start_with?(query)
      return 2 if title.include?(query)

      3
    end

    def screen_with_parent?(item)
      item.respond_to?(:type) && item.type == :screen && item.parent_key.present?
    end

    def section_title(key)
      normalized = key.to_s
      section = @admin_items.find { |item| item.type == :section && item.key.to_s == normalized }
      return section.title.to_s if section

      @sections.find { |item| item.key.to_s == normalized }&.title.to_s
    end
  end
end
