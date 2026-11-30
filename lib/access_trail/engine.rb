require "keystone_ui"

module AccessTrail
  class Engine < ::Rails::Engine
    isolate_namespace AccessTrail

    config.to_prepare { AccessTrail.check! }
  end
end
