module AccessTrail
  class Entry < ActiveRecord::Base
    def self.name_for(gid)
      AccessTrail.name_of.call(GlobalID::Locator.locate(gid))
    rescue ActiveRecord::RecordNotFound
      gid
    end

    def readonly? = persisted? || super

    def delete = raise(ActiveRecord::ReadOnlyRecord, "#{self.class} is marked as readonly")

    def person_name = self.class.name_for(person_gid)

    def acted_as_name = acted_as_gid && self.class.name_for(acted_as_gid)

    def account_name = self.class.name_for(account_gid)
  end
end
