module AccessTrail
  class ApplicationController < AccessTrail.base_controller.constantize
    helper KeystoneUiHelper

    layout -> { AccessTrail.layout }

    private

    def refuse_unless_reader
      person = send(AccessTrail.person_method)
      head :not_found unless person && AccessTrail.reader.call(person)
    end
  end
end
