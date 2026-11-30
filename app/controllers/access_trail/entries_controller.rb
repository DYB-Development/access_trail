module AccessTrail
  class EntriesController < ApplicationController
    before_action :refuse_unless_reader

    def index
      @filters = AccessTrail.filters(params)
      @export_url = [ AccessTrail.export_address, @filters.to_query.presence ].compact.join("?") if AccessTrail.export_address
      names = Hash.new { |known, gid| known[gid] = Entry.name_for(gid) }
      @people = Entry.distinct.pluck(:person_gid).map { |gid| [ names[gid], gid ] }.sort
      @accounts = Entry.distinct.pluck(:account_gid).map { |gid| [ names[gid], gid ] }.sort
      @entry_types = Entry.distinct.order(:entry_type).pluck(:entry_type).map { |entry_type| [ entry_type, entry_type ] }
      @rows = AccessTrail.entries(@filters).map do |entry|
        { who: names[entry.person_gid], entry_type: entry.entry_type, record: entry.record_label, account: names[entry.account_gid], time: helpers.l(entry.created_at, format: :long) }
      end
    end

    private

    def refuse_unless_reader
      person = send(AccessTrail.person_method)
      head :not_found unless person && AccessTrail.reader.call(person)
    end
  end
end
