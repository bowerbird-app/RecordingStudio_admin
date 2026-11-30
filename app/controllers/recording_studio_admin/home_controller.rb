# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeController < ApplicationController
    def show
      @sections = RecordingStudioAdmin.resolve_sections(context: recording_studio_admin_context)
      @search_query = params[:q].to_s.strip
      @search_type = normalized_search_type(params[:type])
      @admin_items = recording_studio_admin_context.available_admin_items(include: %i[sections screens links])
      normalized_query = @search_query.downcase
      @matching_admin_items = if @search_query.present?
                                @admin_items.select do |item|
                                  item.search_text.include?(normalized_query) && matches_search_type?(item)
                                end
                              else
                                []
                              end
      @search_result_groups = search_result_groups(@matching_admin_items)
      @link_groups = @search_query.present? ? [] : link_groups(@admin_items)
    end

    private

    def normalized_search_type(value)
      normalized = value.to_s.downcase
      return normalized if %w[sections screens links].include?(normalized)

      "all"
    end

    def matches_search_type?(item)
      return true if @search_type == "all"

      item.type.to_s.pluralize == @search_type
    end

    def search_result_groups(items)
      section_lookup = @admin_items.select { |item| item.type == :section }.to_h do |item|
        [item.key.to_s, item.title.to_s]
      end

      groups = []
      section_items = items.select { |item| item.type == :section }
      if section_items.any?
        groups << {
          title: I18n.t("recording_studio.admin.home.search_groups.sections", default: "Sections"),
          items: section_items
        }
      end

      link_items = items.select { |item| item.type == :link }
      if link_items.any?
        groups << {
          title: I18n.t("recording_studio.admin.home.search_groups.links", default: "Links"),
          items: link_items
        }
      end

      grouped_screen_items = items.select { |item| item.type == :screen && item.parent_key.present? }
                                  .group_by { |item| item.parent_key.to_s }

      sorted_grouped_screen_items = grouped_screen_items.sort_by do |parent_key, _|
        section_lookup[parent_key] || parent_key
      end

      sorted_grouped_screen_items.each do |parent_key, grouped_items|
        parent_title = section_lookup[parent_key] || parent_key.humanize
        groups << {
          title: I18n.t(
            "recording_studio.admin.home.search_groups.in_section",
            title: parent_title,
            default: "In #{parent_title}"
          ),
          items: grouped_items
        }
      end

      ungrouped_screens = items.select { |item| item.type == :screen && item.parent_key.blank? }
      if ungrouped_screens.any?
        groups << {
          title: I18n.t("recording_studio.admin.home.search_groups.screens", default: "Screens"),
          items: ungrouped_screens
        }
      end
      groups
    end

    def link_groups(items)
      grouped = items.select { |item| item.type == :link }.group_by { |item| item.group.to_s.presence }
      ungrouped = grouped.delete(nil)
      groups = []

      if ungrouped.present?
        groups << {
          title: I18n.t("recording_studio.admin.home.ungrouped_links", default: "Links"),
          items: ungrouped
        }
      end

      grouped.sort_by { |group, _items| group.downcase }.each do |group, group_items|
        groups << { title: group, items: group_items }
      end

      groups
    end
  end
end
