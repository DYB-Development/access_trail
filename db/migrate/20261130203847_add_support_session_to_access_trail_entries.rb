class AddSupportSessionToAccessTrailEntries < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_reference :access_trail_entries, :support_session, index: concurrently, if_not_exists: true
  end

  private

  def concurrently
    connection.index_algorithms.key?(:concurrently) ? { algorithm: :concurrently } : {}
  end
end
