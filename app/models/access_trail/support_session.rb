module AccessTrail
  class SupportSession < ActiveRecord::Base
    validates :reason, presence: true

    def readonly? = (persisted? && (ended_at_in_database || changed != [ "ended_at" ])) || super
  end
end
