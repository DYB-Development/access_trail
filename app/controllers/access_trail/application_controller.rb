module AccessTrail
  class ApplicationController < AccessTrail.base_controller.constantize
    helper KeystoneUiHelper

    layout -> { AccessTrail.layout }
  end
end
