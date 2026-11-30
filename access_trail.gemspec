require_relative "lib/access_trail/version"

Gem::Specification.new do |spec|
  spec.name        = "access_trail"
  spec.version     = AccessTrail::VERSION
  spec.authors     = [ "tylercschneider" ]
  spec.email       = [ "tylercschneider@gmail.com" ]
  spec.homepage    = "https://github.com/DYB-Development/access_trail"
  spec.summary     = "Records who accessed which record in a host app and lists those entries on a page."
  spec.description = "access_trail keeps an append-only table of entries naming who accessed which record, in which account and when, and shows them on a mounted page to the people the host allows."
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib,the_local}/**/*", "LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.1.3"
  spec.add_dependency "keystone_ui", ">= 0.115.0"
end
