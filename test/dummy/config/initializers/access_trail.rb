AccessTrail.base_controller = "ApplicationController"
AccessTrail.person_method = :signed_in_person
AccessTrail.layout = "application"
AccessTrail.reader = ->(person) { person.id == "ana" }
AccessTrail.name_of = ->(person_or_account) { person_or_account.id.capitalize }
AccessTrail.starter = ->(person) { person.id == "ana" }
