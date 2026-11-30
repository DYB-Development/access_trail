module AccessTrail
  class EntriesController < ApplicationController
    before_action :refuse_unless_reader

    def index
    end

    private

    def refuse_unless_reader
      head :not_found unless AccessTrail.reader.call(send(AccessTrail.person_method))
    end
  end
end
