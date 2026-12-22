# frozen_string_literal: true

module RecordingStudioAdmin
  class HomeWidgetTrash
    def self.enable!(recordable_class)
      ensure_loaded!
      RecordingStudio.enable_capability(:trashable, on: recordable_class.name)
    end

    def self.ensure_loaded!
      return if RecordingStudio::Recording.method_defined?(:recording_studio_trashable_trash!)

      require "recording_studio_trashable/configuration"
      require "recording_studio_trashable/authorization"
      require "recording_studio_trashable/copy"
      require "recording_studio_trashable/retention_policy"
      require "recording_studio_trashable/purge_stamp"
      require "recording_studio/trashable/capabilities/trashable"
      install_module_methods!
    end

    def self.install_module_methods!
      install_configuration!
      install_authorization!
      install_retention_hooks!
    end

    def self.install_configuration!
      return if RecordingStudioTrashable.respond_to?(:configuration)

      RecordingStudioTrashable.define_singleton_method(:configuration) do
        @configuration ||= RecordingStudioTrashable::Configuration.new
      end
    end

    def self.install_authorization!
      return if RecordingStudioTrashable.respond_to?(:authorized?)

      RecordingStudioTrashable.define_singleton_method(:authorized?) do |action:, actor:, recording:, controller: nil|
        RecordingStudioTrashable::Authorization.authorized?(
          action: action,
          actor: actor,
          recording: recording,
          controller: controller
        )
      end
    end

    def self.install_retention_hooks!
      install_retention_flag!
      install_capability_options!
    end

    def self.install_retention_flag!
      return if RecordingStudioTrashable.respond_to?(:allow_user_retention_settings?)

      RecordingStudioTrashable.define_singleton_method(:allow_user_retention_settings?) do
        configuration.allow_user_retention_settings == true
      end
    end

    def self.install_capability_options!
      return if RecordingStudioTrashable.respond_to?(:capability_options_for)

      RecordingStudioTrashable.define_singleton_method(:capability_options_for) do |recording_or_type|
        type_name = recording_or_type.is_a?(Class) ? recording_or_type.name : recording_or_type.to_s
        RecordingStudio.capability_options(:trashable, for: type_name).to_h.symbolize_keys
      rescue NoMethodError
        {}
      end
    end
  end
end
