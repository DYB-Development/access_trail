module AccessTrail
  class Entry < ActiveRecord::Base
    module Unchangeable
      def update_all(...) = raise(ActiveRecord::ReadOnlyRecord, "#{klass} rows cannot be changed")

      def delete_all = raise(ActiveRecord::ReadOnlyRecord, "#{klass} rows cannot be removed")

      def upsert_all(...) = raise(ActiveRecord::ReadOnlyRecord, "#{klass} rows cannot be changed")
    end

    relation_delegate_class(ActiveRecord::Relation).include(Unchangeable)

    def self.name_for(gid)
      located = GlobalID::Locator.locate(gid)
      located ? AccessTrail.name_of.call(located) : gid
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
