# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeWidgetsController < ApplicationController
    before_action :load_home_widgets

    rescue_from HomeWidgets::NotReady, with: :render_not_ready
    rescue_from HomeWidgets::UnknownWidget, HomeWidgets::UnknownUsage, with: :render_unknown
    rescue_from RecordingStudioOrderable::NotAuthorized, with: :render_forbidden

    helper_method :home_widgets_modal_screen?

    def index
      render layout: false if home_widgets_modal_screen?
    end

    def new
      render layout: false if home_widgets_modal_screen?
    end

    def create
      @home_widgets.add!(widget_params)
      render_mutation
    end

    def update
      @home_widgets.move!(id: params[:id], position: params[:position])
      render_order
    end

    def destroy
      @home_widgets.remove!(params[:id])
      render_mutation
    end

    def home_widgets_modal_screen?
      requested = request.headers["Turbo-Frame"].to_s
      requested == HomeWidgets.screen_frame_id
    end

    private

    def load_home_widgets
      Authorization.authorize!(recording_studio_admin_context, role: :edit)
      @home_widgets = HomeWidgets.new(recording_studio_admin_context)
    end

    def widget_params
      params.permit(:widget_key, :section_key, :screen_key, :source, :view_variant, params: {})
    end

    def render_mutation
      @home_widgets = HomeWidgets.new(recording_studio_admin_context)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to home_widgets_path }
      end
    end

    def render_order
      @home_widgets = HomeWidgets.new(recording_studio_admin_context)
      respond_to do |format|
        format.turbo_stream
        format.json { render json: { ok: true } }
        format.html { redirect_to home_widgets_path }
      end
    end

    def render_not_ready
      render plain: I18n.t("recording_studio.admin.home.upgrade_description"), status: :unprocessable_entity
    end

    def render_unknown
      head :unprocessable_entity
    end
  end
end
