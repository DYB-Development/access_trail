module AccessTrail
  class SupportSession < ActiveRecord::Base
    validates :reason, presence: true

    def staff_name = Entry.name_for(staff_gid)

    def acted_as_name = Entry.name_for(acted_as_gid)

    def account_name = Entry.name_for(account_gid)

    def readonly? = (persisted? && (ended_at_in_database || changed != [ "ended_at" ])) || super
  end
end
