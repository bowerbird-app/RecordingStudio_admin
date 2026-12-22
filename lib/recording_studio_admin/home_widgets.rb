# frozen_string_literal: true

require "recording_studio_admin/home_widgets/identity"
require "recording_studio_admin/home_widgets/query"
require "recording_studio_admin/home_widgets/placement"
require "recording_studio_admin/home_widgets/catalog"
require "recording_studio_admin/home_widgets/trash"
require "recording_studio_admin/home_widgets/store"

module RecordingStudioAdmin
  # Saved widget usages on an admin root, ordered with Recording Studio Orderable.
  class HomeWidgets
    MODAL_ID = "manage-home-widgets"
    FRAME_ID = "admin-home-widgets"

    class NotReady < StandardError; end
    class UnknownWidget < StandardError; end
    class UnknownUsage < StandardError; end

    Rendered = Data.define(:widget, :parent, :parent_key, :available)

    def self.screen_frame_id
      FlatPack::Modal::Component.screen_frame_id(MODAL_ID)
    end

    def initialize(context)
      @context = context
    end

    def editable?
      Authorization.authorize!(@context, role: :edit)
      true
    rescue AuthorizationFailed
      false
    end

    def ready?
      query.ready?
    end

    def renderables
      catalog.renderables
    end

    def saved
      catalog.saved
    end

    def picker_groups
      catalog.picker_groups
    end

    def added?(widget)
      catalog.added?(widget)
    end

    def add!(attributes)
      store.add!(attributes)
    end

    def move!(id:, position:)
      store.move!(id: id, position: position)
    end

    def remove!(id)
      store.remove!(id)
    end

    private

    def query
      @query ||= Query.new(@context)
    end

    def catalog
      @catalog ||= Catalog.new(query)
    end

    def store
      @store ||= Store.new(query)
    end
  end
end
