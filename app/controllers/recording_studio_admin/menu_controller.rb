# frozen_string_literal: true

module RecordingStudioAdmin
  class MenuController < ApplicationController
    # Plain modals load this frame. Navigable modals load "#{modal_id}-screen".
    HOME_FRAME_ID = "admin-home"
    NAVIGABLE_MODAL_ID_FORMAT = /\A[A-Za-z][A-Za-z0-9_-]*\z/

    helper_method :home_row_subtitle, :admin_home_navigable_modal_id, :admin_home_search_frame

    def show
      load_home
      render layout: false if admin_home_navigable_modal_id
    end

    # FlatPack navigable modals request Turbo-Frame "#{id}-screen" and expect
    # FlatPack::Modal::Screen. Any other request, including the plain admin-home
    # frame, keeps the full page.
    def admin_home_navigable_modal_id
      frame_id = requested_turbo_frame_id.to_s.strip
      return if frame_id.empty? || frame_id == HOME_FRAME_ID
      return unless defined?(FlatPack::Modal::Component)

      modal_id = modal_id_for_screen_frame(frame_id)
      return if modal_id.nil?
      return unless FlatPack::Modal::Component.screen_frame_id(modal_id) == frame_id

      modal_id
    end

    def admin_home_search_frame
      modal_id = admin_home_navigable_modal_id
      return HOME_FRAME_ID if modal_id.blank?

      FlatPack::Modal::Component.screen_frame_id(modal_id)
    end

    # A screen row keeps its parent section as the subtitle, in place of a group heading.
    def home_row_subtitle(item)
      return item.subtitle unless screen_with_parent?(item)

      section_title(item.parent_key).presence || item.subtitle
    end

    private

    def load_home
      @sections = RecordingStudioAdmin.resolve_sections(context: recording_studio_admin_context)
      @search_query = params[:q].to_s.strip
      @search_type = normalized_search_type(params[:type])
      @admin_items = recording_studio_admin_context.available_admin_items(include: %i[sections screens links])
      @browse_links = browse_links
      @matching_admin_items = ranked_matches
      @home_search = home_search
    end

    def requested_turbo_frame_id
      return turbo_frame_request_id if respond_to?(:turbo_frame_request_id, true)
      return unless request.respond_to?(:headers)

      request.headers["Turbo-Frame"]
    end

    def modal_id_for_screen_frame(frame_id)
      suffix = "-screen"
      return unless frame_id.end_with?(suffix)

      modal_id = frame_id.delete_suffix(suffix)
      return unless modal_id.match?(NAVIGABLE_MODAL_ID_FORMAT)

      modal_id
    end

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

    def home_search
      SearchRows.new(
        items: @admin_items,
        sections: @sections,
        links: @browse_links,
        matches: @matching_admin_items,
        query: @search_query,
        subtitle_for: method(:home_row_subtitle)
      )
    end
  end

  class MenuController
    class SearchRows
      Row = Data.define(:item, :type, :subtitle, :hidden, :data)

      def initialize(items:, sections:, links:, matches:, query:, subtitle_for:)
        @items = items
        @sections = sections
        @links = links
        @matches = matches
        @query = query.to_s
        @subtitle_for = subtitle_for
      end

      def rows
        @rows ||= @query.present? ? search_rows : browse_rows
      end

      def list_hidden?
        visible_count.zero?
      end

      def empty_search_hidden?
        @query.blank? || @matches.any?
      end

      def empty_sections_hidden?
        @query.present? || @sections.any?
      end

      def visible_count
        @visible_count ||= rows.count { |row| !row.hidden }
      end

      private

      def search_rows
        hidden_items = @items.reject { |item| @matches.include?(item) }
        shown = @matches.map { |item| admin_row(item, hidden: false) }
        shown + hidden_items.map { |item| admin_row(item, hidden: true) } + browse_section_rows(hidden: true)
      end

      def browse_rows
        concealed = @items.reject { |item| item.type == :link }
        shown_links = @links.map { |item| admin_row(item, hidden: false) }
        shown_links + browse_section_rows(hidden: false) + concealed.map { |item| admin_row(item, hidden: true) }
      end

      def browse_section_rows(hidden:)
        @sections.map { |section| browse_row(section, hidden: hidden) }
      end

      def admin_row(item, hidden:)
        Row.new(item: item, type: item.type, subtitle: @subtitle_for.call(item), hidden: hidden,
                data: item_data(item, type: item.type))
      end

      def browse_row(section, hidden:)
        Row.new(item: section, type: :section, subtitle: section.subtitle, hidden: hidden,
                data: item_data(section, type: :section).merge(browse_section: "true", search_text: ""))
      end

      def item_data(item, type:)
        {
          recording_studio_admin__home_search_target: "item",
          title: item.title.to_s,
          search_text: searchable_text(item),
          type: type.to_s,
          key: item.key.to_s
        }
      end

      def searchable_text(item)
        return "" unless item.respond_to?(:search_text)

        item.search_text.to_s
      end
    end
  end
end
