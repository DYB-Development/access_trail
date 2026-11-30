# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_30_204035) do
  create_table "access_trail_entries", force: :cascade do |t|
    t.string "person_gid", null: false
    t.string "account_gid", null: false
    t.string "entry_type", null: false
    t.string "record_type"
    t.string "record_code"
    t.string "record_label"
    t.string "detail"
    t.string "address"
    t.datetime "created_at", null: false
    t.string "acted_as_gid"
    t.integer "support_session_id"
    t.index ["created_at"], name: "index_access_trail_entries_on_created_at"
    t.index ["support_session_id"], name: "index_access_trail_entries_on_support_session_id"
  end

  create_table "access_trail_support_sessions", force: :cascade do |t|
    t.string "staff_gid", null: false
    t.string "acted_as_gid", null: false
    t.string "account_gid", null: false
    t.string "reason", null: false
    t.datetime "started_at", null: false
    t.datetime "ended_at"
  end

  add_foreign_key "access_trail_entries", "access_trail_support_sessions", column: "support_session_id"
end
