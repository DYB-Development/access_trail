module AccessTrail
  class EntriesController < ApplicationController
    before_action :refuse_unless_reader

    def index
    end

    private

    def refuse_unless_reader
      person = send(AccessTrail.person_method)
      head :not_found unless person && AccessTrail.reader.call(person)
    end
  end
end
