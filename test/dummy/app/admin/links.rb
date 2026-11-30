# frozen_string_literal: true

module AdminScreens
  module Links
    def self.register!
      RecordingStudioAdmin.register_link(
        :install_guide,
        label: "Install guide",
        description: "How to mount admin in a host app",
        icon: :arrow_down_tray,
        path: ->(context) { context.controller.main_app.docs_install_path }
      )

      RecordingStudioAdmin.register_link(
        :public_api,
        label: "Public API",
        description: "Methods a host can call",
        icon: :code_bracket,
        group: "Reference",
        path: "/docs/methods"
      )

      RecordingStudioAdmin.register_link(
        :hidden_billing,
        label: "Hidden billing",
        description: "A shortcut that stays off this demo",
        icon: :lock,
        group: "Reference",
        path: "/billing",
        visible_if: ->(_context) { false }
      )
    end
  end
end
