class AddActedAsGidToAccessTrailEntries < ActiveRecord::Migration[8.1]
  def change
    add_column :access_trail_entries, :acted_as_gid, :string
  end
end
