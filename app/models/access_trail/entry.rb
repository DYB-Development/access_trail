module AccessTrail
  class Entry < ActiveRecord::Base
    def readonly? = persisted? || super
  end
end
