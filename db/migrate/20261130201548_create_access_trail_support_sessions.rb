class CreateAccessTrailSupportSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :access_trail_support_sessions do |t|
      t.string :staff_gid, null: false
      t.string :acted_as_gid, null: false
      t.string :account_gid, null: false
      t.string :reason, null: false
      t.datetime :started_at, null: false
      t.datetime :ended_at
    end

    add_reference :access_trail_entries, :support_session, foreign_key: { to_table: :access_trail_support_sessions }
  end
end
