require "test_helper"

class GemFilesTest < ActiveSupport::TestCase
  test "the packaged gem ships its info, install and develop agents" do
    files = Gem::Specification.load(File.expand_path("../access_trail.gemspec", __dir__)).files

    assert_equal %w[the_local/agents/access_trail-develop.md the_local/agents/access_trail-info.md the_local/agents/access_trail-install.md], files.grep(%r{\Athe_local/agents/}).sort
  end
end
