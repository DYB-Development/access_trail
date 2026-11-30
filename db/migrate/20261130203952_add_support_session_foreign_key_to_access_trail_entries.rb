class AddSupportSessionForeignKeyToAccessTrailEntries < ActiveRecord::Migration[8.1]
  def up
    return if foreign_key_exists?(:access_trail_entries, :access_trail_support_sessions, column: :support_session_id)

    add_foreign_key :access_trail_entries, :access_trail_support_sessions, column: :support_session_id, validate: false
  end

  def down
    remove_foreign_key :access_trail_entries, :access_trail_support_sessions, column: :support_session_id, if_exists: true
  end
end
