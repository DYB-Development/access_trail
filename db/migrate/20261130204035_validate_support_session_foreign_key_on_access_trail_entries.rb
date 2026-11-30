class ValidateSupportSessionForeignKeyOnAccessTrailEntries < ActiveRecord::Migration[8.1]
  def up
    return unless connection.supports_validate_constraints?

    validate_foreign_key :access_trail_entries, :access_trail_support_sessions, column: :support_session_id
  end
end
