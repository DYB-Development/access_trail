class DeletedRecord
  include GlobalID::Identification

  attr_reader :id

  def self.find(id) = raise(ActiveRecord::RecordNotFound)

  def initialize(id)
    @id = id
  end
end
