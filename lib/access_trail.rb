require "access_trail/version"
require "access_trail/engine"

module AccessTrail
  class UnsetSettingError < StandardError; end
  class RetentionError < StandardError; end
  class NotRecordedError < StandardError; end

  SETTINGS = %i[base_controller person_method layout reader name_of].freeze

  FILTERS = %i[person account entry_type from to].freeze

  PRUNE_TASK = "access_trail:prune".freeze

  mattr_accessor(*SETTINGS)
  mattr_accessor :export_address
  mattr_accessor :starter
  mattr_accessor :retention, default: 1.year
  mattr_accessor :session_time_limit, default: 8.hours

  def self.record(person:, account:, entry_type:, acted_as: nil, record_type: nil, record_code: nil, record_label: nil, detail: nil, address: nil)
    Entry.create!(person_gid: person.to_global_id.to_s, acted_as_gid: acted_as&.to_global_id&.to_s, account_gid: account.to_global_id.to_s, entry_type: entry_type, record_type: record_type, record_code: record_code, record_label: record_label, detail: detail, address: address)
  end

  def self.record!(**details)
    record(**details)
  rescue ActiveRecord::ActiveRecordError => error
    raise NotRecordedError, "The access trail entry could not be written: #{error.message}"
  end

  def self.start_support_session(staff:, acted_as:, account:, reason:, address: nil)
    support_session = SupportSession.new(staff_gid: staff.to_global_id.to_s, acted_as_gid: acted_as.to_global_id.to_s, account_gid: account.to_global_id.to_s, reason: reason, started_at: Time.current)
    return support_session.tap { support_session.errors.add(:base, "#{name_of.call(staff)} may not start a support session.") } unless starter&.call(staff)

    return support_session unless support_session.save
    record_in(support_session, entry_type: "Support sign-in started", detail: reason, address: address)
    support_session
  end

  def self.end_support_session(support_session, address: nil, detail: nil)
    support_session.update!(ended_at: Time.current)
    record_in(support_session, entry_type: "Support sign-in ended", detail: detail, address: address)
  end

  def self.record_in(support_session, entry_type:, **details)
    Entry.create!(person_gid: support_session.staff_gid, acted_as_gid: support_session.acted_as_gid, account_gid: support_session.account_gid, support_session_id: support_session.id, entry_type: entry_type, **details)
  end

  def self.record_export(person:, account:, filters:, address: nil)
    used = filters(filters).map { |filter, value| "#{filter} #{value}" }
    record(person: person, account: account, entry_type: "Exported", address: address, detail: used.any? ? "Filters: #{used.join(", ")}" : "No filters")
  end

  def self.prune
    Entry.transaction(requires_new: true) do
      removed = ActiveRecord::Relation.instance_method(:delete_all).bind_call(Entry.where(created_at: ...retention.ago))
      Entry.create!(person_gid: PRUNE_TASK, account_gid: PRUNE_TASK, entry_type: "Pruned", detail: "Removed #{removed} #{"entry".pluralize(removed)} older than #{retention.inspect}")
    end
  end

  def self.filters(given)
    FILTERS.index_with { |filter| given[filter].presence }.compact
  end

  def self.entries(given = {})
    filters = filters(given)
    entries = Entry.order(created_at: :desc, id: :desc)
    entries = entries.where(person_gid: filters[:person]) if filters[:person]
    entries = entries.where(account_gid: filters[:account]) if filters[:account]
    entries = entries.where(entry_type: filters[:entry_type]) if filters[:entry_type]
    from, to = day(filters[:from]), day(filters[:to])
    entries = entries.where(created_at: from.beginning_of_day..) if from
    entries = entries.where(created_at: ..to.end_of_day) if to
    entries
  end

  def self.day(value)
    Date.iso8601(value) if value
  rescue Date::Error
    nil
  end
  private_class_method :day

  def self.check!
    unset = SETTINGS.reject { |setting| public_send(setting) }
    raise UnsetSettingError, unset.map { |setting| "AccessTrail.#{setting} is not set" }.join("\n") if unset.any?
    raise RetentionError, "AccessTrail.retention must be at least one year" if retention < 1.year
  end
end
