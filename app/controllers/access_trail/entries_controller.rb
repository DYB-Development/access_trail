module AccessTrail
  class EntriesController < ApplicationController
    before_action :refuse_unless_reader

    def index
      names = Hash.new { |known, gid| known[gid] = name_for(gid) }
      @rows = Entry.order(created_at: :desc, id: :desc).map do |entry|
        { who: names[entry.person_gid], entry_type: entry.entry_type, record: entry.record_label, account: names[entry.account_gid], time: helpers.l(entry.created_at, format: :long) }
      end
    end

    private

    def name_for(gid)
      AccessTrail.name_of.call(GlobalID::Locator.locate(gid))
    rescue ActiveRecord::RecordNotFound
      gid
    end

    def refuse_unless_reader
      person = send(AccessTrail.person_method)
      head :not_found unless person && AccessTrail.reader.call(person)
    end
  end
end
