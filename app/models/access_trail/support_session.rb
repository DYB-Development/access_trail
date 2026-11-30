module AccessTrail
  class SupportSession < ActiveRecord::Base
    validates :reason, presence: true
  end
end
