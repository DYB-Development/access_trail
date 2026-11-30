module AccessTrail
  class Entry < ActiveRecord::Base
    def readonly? = persisted? || super

    def person_name = name_for(person_gid)

    def acted_as_name = acted_as_gid && name_for(acted_as_gid)

    def account_name = name_for(account_gid)

    private

    def name_for(gid)
      AccessTrail.name_of.call(GlobalID::Locator.locate(gid))
    rescue ActiveRecord::RecordNotFound
      gid
    end
  end
end
