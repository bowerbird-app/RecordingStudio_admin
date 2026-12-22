# frozen_string_literal: true

RecordingStudioAdmin::Engine.routes.draw do
  root "home#show"

  get "menu", to: "menu#show", as: :menu
  get "sections", to: "menu#show", as: :sections
  get "home_widgets", to: "home_widgets#index", as: :home_widgets
  get "home_widgets/new", to: "home_widgets#new", as: :new_home_widget
  post "home_widgets", to: "home_widgets#create"
  patch "home_widgets", to: "home_widgets#update", as: :order_home_widgets
  delete "home_widgets/:id", to: "home_widgets#destroy", as: :home_widget
  get "sections/:key", to: "sections#show", as: :section
  get "sections/:section_key/widgets/:widget_key", to: "section_widgets#show", as: :section_widget,
                                                   constraints: { widget_key: %r{[^/]+(?:\.[^/]+)*} }, format: false
  get "screens/:key", to: "screens#show", as: :screen
  get "screens/:key/chart", to: "screens#chart", as: :screen_chart
  get "screens/:key/table", to: "screens#table", as: :screen_table
  get "screens/:key/table_count", to: "screens#table_count", as: :screen_table_count
  get "screens/:key/filters/:filter_key/options", to: "screen_filter_options#index", as: :screen_filter_options
  get "screens/:screen_key/widgets/:widget_key", to: "screen_widgets#show", as: :screen_widget,
                                                 constraints: { widget_key: %r{[^/]+(?:\.[^/]+)*} }, format: false
end
