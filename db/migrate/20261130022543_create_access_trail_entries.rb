class CreateAccessTrailEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :access_trail_entries do |t|
      t.string :person_gid, null: false
      t.string :account_gid, null: false
      t.string :entry_type, null: false
      t.string :record_type
      t.string :record_code
      t.string :record_label
      t.string :detail
      t.string :address
      t.datetime :created_at, null: false, index: true
    end
  end
end
