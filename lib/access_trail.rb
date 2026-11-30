require "access_trail/version"
require "access_trail/engine"

module AccessTrail
  def self.record(person:, account:, entry_type:, record_type: nil, record_code: nil, record_label: nil, detail: nil, address: nil)
    Entry.create!(person_gid: person.to_global_id.to_s, account_gid: account.to_global_id.to_s, entry_type: entry_type, record_type: record_type, record_code: record_code, record_label: record_label, detail: detail, address: address)
  end
end
