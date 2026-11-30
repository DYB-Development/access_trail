require "access_trail/version"
require "access_trail/engine"

module AccessTrail
  def self.record(person:, account:, entry_type:)
    Entry.create!(person_gid: person.to_global_id.to_s, account_gid: account.to_global_id.to_s, entry_type: entry_type)
  end
end
