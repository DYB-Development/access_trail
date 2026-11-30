module AccessTrail
  class Entry < ActiveRecord::Base
    def readonly? = persisted? || super

    def person_name = AccessTrail.name_of.call(GlobalID::Locator.locate(person_gid))
  end
end
