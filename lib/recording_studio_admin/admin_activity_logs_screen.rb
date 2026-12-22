# frozen_string_literal: true

module RecordingStudioAdmin
  class AdminActivityLogsScreen < RecordingStudioAdmin::Screen
    key "admin_activity_logs"
    icon :clipboard_document_list
    title "Admin activity logs"
    subtitle "Review admin CRUD changes and resource actions"
    blast_radius :site

    query { |_context| audit_log_model.all }
    filter :date_range, field: :occurred_at, default: :last_30_days
    filter :group_by, values: %i[hour day week month year], default: :day
    filter :outcome, options: -> { audit_log_model.distinct.order(:outcome).pluck(:outcome) }
    filter :resource_key, options: -> { audit_log_model.distinct.order(:resource_key).pluck(:resource_key) }
    filter_presentation :modal, inline_count: 2

    summary do
      label "Admin events"
      change_good_when :up
    end

    chart do
      title "Activity over time"
      type :area
      series do |context|
        [{
          name: "Admin events",
          data: RecordingStudioAdmin::AdminActivityLogsSupport.date_series(
            context.query_result.relation,
            field: :occurred_at,
            bucket: context.filter_value(:group_by) || :day
          )
        }]
      end
    end

    table do
      filter :search, apply: lambda { |relation, value, _context|
        if value.present?
          query = [
            "resource_key ILIKE :q OR action_key ILIKE :q OR outcome ILIKE :q",
            "actor_type ILIKE :q OR record_type ILIKE :q OR request_id ILIKE :q"
          ].join(" OR ")

          relation.where(
            query,
            q: RecordingStudioAdmin::AdminActivityLogsSupport.safe_like(value)
          )
        else
          relation
        end
      }

      column :occurred_at
      column :actor,
             sortable: false,
             value: ->(row, context) { RecordingStudioAdmin::AdminActivityLogsScreen.actor_label(row, context: context) }
      column :admin_action,
             title: "Action",
             sortable: false,
             value: ->(row, _context) { RecordingStudioAdmin::AdminActivityLogsScreen.action_label(row) }
      column :record,
             sortable: false,
             value: ->(row, _context) { RecordingStudioAdmin::AdminActivityLogsScreen.record_label(row) }
      column :error_message, title: "Error", sortable: false
      column :outcome,
             display: :badge,
             display_options: lambda { |_row, _context, value|
               {
                 text: value.to_s.humanize,
                 style: RecordingStudioAdmin::AdminActivityLogsScreen.outcome_badge_style(value),
                 size: :sm
               }
             }

      default_sort :occurred_at, direction: :desc
      paginate per_page: 25
    end

    class << self
      def audit_log_model
        return ::AdminAuditLog if defined?(::AdminAuditLog)

        raise RecordingStudioAdmin::DefinitionNotFound,
              "Admin activity logs require an AdminAuditLog model in the host app"
      end

      def action_label(log)
        "#{log.resource_key}.#{log.action_key}"
      end

      def actor_label(log, context: nil, actors: nil)
        type = log.actor_type
        id = log.actor_id
        return "System" if type.blank? && id.blank?
        return type if id.blank?

        actor = lookup_actor(type, id, actors || actors_for_context(context) || load_actors([log]))
        actor_display_name(actor).presence || "#{type} ##{id}"
      end

      def record_label(log)
        polymorphic_label(log.record_type, log.record_id)
      end

      def outcome_badge_style(outcome)
        case outcome.to_s
        when "performed"
          :success
        when "validation_failed"
          :warning
        when "failed", "denied"
          :danger
        else
          :default
        end
      end

      private

      def polymorphic_label(type, id)
        return "System" if type.blank? && id.blank?
        return type if id.blank?

        "#{type} ##{id}"
      end

      def lookup_actor(type, id, actors)
        actors[[type.to_s, id.to_s]]
      end

      def actors_for_context(context)
        return unless context.respond_to?(:table_result)

        rows = context.table_result&.rows
        return if rows.nil?

        cache_key = :@admin_activity_log_actors
        return context.instance_variable_get(cache_key) if context.instance_variable_defined?(cache_key)

        loaded = load_actors(rows)
        context.instance_variable_set(cache_key, loaded)
        loaded
      end

      def load_actors(rows)
        rows.group_by { |row| row.actor_type.to_s }.each_with_object({}) do |(type, type_rows), actors|
          load_actors_of_type(type, type_rows).each do |actor|
            actors[[type, actor.id.to_s]] = actor
          end
        end
      end

      def load_actors_of_type(type, rows)
        klass = actor_class_for(type)
        return [] unless klass

        ids = rows.filter_map { |row| row.actor_id.presence&.to_s }.uniq
        ids.select! { |id| usable_actor_id?(klass, id) }
        return [] if ids.empty?

        records = actor_records_for(klass, ids)
        warm_user_profiles(records)
        records
      rescue StandardError
        []
      end

      def actor_class_for(type)
        return if type.blank?

        klass = type.safe_constantize
        klass if klass.is_a?(Class) && klass < ActiveRecord::Base
      rescue StandardError
        nil
      end

      def usable_actor_id?(klass, id)
        value = id.to_s
        return false if value.blank?

        actor_id_matches_type?(value, primary_key_type(klass))
      rescue StandardError
        true
      end

      def actor_id_matches_type?(value, type)
        case type
        when :uuid
          value.match?(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)
        when :integer, :bigint
          value.match?(/\A-?\d+\z/)
        else
          true
        end
      end

      def primary_key_type(klass)
        klass.type_for_attribute(klass.primary_key).type
      end

      def actor_records_for(klass, ids)
        relation = klass.where(klass.primary_key => ids)
        relation = relation.includes(:profile) if profile_association?(klass, relation)
        Array(relation)
      end

      def profile_association?(klass, relation)
        relation.respond_to?(:includes) &&
          klass.respond_to?(:reflect_on_association) &&
          klass.reflect_on_association(:profile)
      end

      def warm_user_profiles(records)
        users = records.select { |record| user_actor?(record) }
        return if users.empty?
        return unless defined?(RecordingStudioUser::Profile) && defined?(RecordingStudio::Recording)

        profiles = RecordingStudioUser::Profile.where(user_id: users.map(&:id)).to_a
        remember_user_profiles(users, profiles, profile_recordings_for(profiles))
      rescue StandardError
        nil
      end

      def profile_recordings_for(profiles)
        return [] if profiles.empty?

        scope = RecordingStudio::Recording.includes(:recordable).where(
          recordable_type: RecordingStudioUser::Profile.name,
          recordable_id: profiles.map(&:id)
        )
        scope = scope.where(trashed_at: nil) if recording_trashed_at?
        scope.to_a
      end

      def recording_trashed_at?
        RecordingStudio::Recording.column_names.include?("trashed_at")
      rescue StandardError
        false
      end

      def remember_user_profiles(users, profiles, recordings)
        return unless profile_memo_writable?

        memo = RecordingStudioUser::ProfileMemo
        store = memo.by_user_id || {}
        profiles_by_user_id = profiles.index_by(&:user_id)
        recordings_by_profile_id = recordings.index_by(&:recordable_id)
        users.each { |user| store[user.id] = profile_memo_entry(user, profiles_by_user_id, recordings_by_profile_id) }
        memo.by_user_id = store
      end

      def profile_memo_writable?
        defined?(RecordingStudioUser::ProfileMemo) &&
          RecordingStudioUser::ProfileMemo.respond_to?(:by_user_id) &&
          RecordingStudioUser::ProfileMemo.respond_to?(:by_user_id=)
      end

      def profile_memo_entry(user, profiles_by_user_id, recordings_by_profile_id)
        profile = profiles_by_user_id[user.id]
        { generation: 0, recording: profile && recordings_by_profile_id[profile.id] }
      end

      def actor_display_name(actor)
        return if actor.nil?

        recording_studio_user_name(actor) || named_actor_value(actor)
      end

      def recording_studio_user_name(actor)
        return unless user_actor?(actor)
        return unless defined?(RecordingStudioUser) && RecordingStudioUser.respond_to?(:display_name_for)

        usable_actor_name(RecordingStudioUser.display_name_for(actor))
      rescue StandardError
        nil
      end

      def named_actor_value(actor)
        %i[display_name full_name name email].filter_map do |method_name|
          usable_actor_name(actor.public_send(method_name)) if actor.respond_to?(method_name)
        end.first
      end

      def usable_actor_name(value)
        text = value.to_s.strip
        return if text.blank? || text == "User"

        text
      end

      def user_actor?(actor)
        return false unless actor
        return true if actor.respond_to?(:profile)
        return true if defined?(User) && actor.is_a?(User)

        defined?(RecordingStudioUser::ProfiledUser) && actor.is_a?(RecordingStudioUser::ProfiledUser)
      end
    end
  end
end
