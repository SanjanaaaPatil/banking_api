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

ActiveRecord::Schema[8.0].define(version: 2025_07_03_045216) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bank_accounts", force: :cascade do |t|
    t.string "account_number"
    t.string "account_type"
    t.decimal "balance"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_bank_accounts_on_client_id"
  end

  create_table "beneficiaries", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.bigint "bank_account_id", null: false
    t.string "name"
    t.string "account_number"
    t.boolean "approved", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bank_account_id"], name: "index_beneficiaries_on_bank_account_id"
    t.index ["client_id"], name: "index_beneficiaries_on_client_id"
  end

  create_table "booking_items", force: :cascade do |t|
    t.bigint "booking_id", null: false
    t.bigint "ticket_type_id", null: false
    t.integer "quantity"
    t.decimal "subtotal_price"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_booking_items_on_booking_id"
    t.index ["ticket_type_id"], name: "index_booking_items_on_ticket_type_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.bigint "event_customer_id", null: false
    t.integer "total_tickets"
    t.decimal "total_price"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_customer_id"], name: "index_bookings_on_event_customer_id"
    t.index ["event_id"], name: "index_bookings_on_event_id"
  end

  create_table "clients", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_clients_on_email", unique: true
  end

  create_table "contacts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "courses", primary_key: "course_id", id: :serial, force: :cascade do |t|
    t.text "course_name"
  end

  create_table "customers", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "custs", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "employee", id: :serial, force: :cascade do |t|
    t.text "name"
    t.integer "age"
    t.text "position"
  end

  create_table "event_customers", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "event_organizers", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "events", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.datetime "date"
    t.string "venue"
    t.bigint "event_organizer_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_organizer_id"], name: "index_events_on_event_organizer_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.string "message"
    t.boolean "read"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_notifications_on_client_id"
  end

  create_table "posts", force: :cascade do |t|
    t.string "title"
    t.text "body"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "resident", primary_key: "r_id", id: :serial, force: :cascade do |t|
    t.text "name"
    t.text "area"
    t.integer "flat_no"
  end

  create_table "socials", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "students", id: :serial, force: :cascade do |t|
    t.string "student_name", limit: 100
    t.integer "student_age"
    t.string "final_grade", limit: 5
    t.integer "total_marks"
    t.text "student_email"
    t.integer "course_id"
  end

  create_table "ticket_types", force: :cascade do |t|
    t.string "name"
    t.decimal "price"
    t.integer "quantity"
    t.bigint "event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_ticket_types_on_event_id"
  end

  create_table "transactions", force: :cascade do |t|
    t.bigint "sender_account_id", null: false
    t.decimal "amount", precision: 15, scale: 2, null: false
    t.string "status", default: "pending"
    t.string "transaction_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "beneficiary_id", null: false
    t.index ["beneficiary_id"], name: "index_transactions_on_beneficiary_id"
    t.index ["sender_account_id"], name: "index_transactions_on_sender_account_id"
  end

  create_table "user1s", force: :cascade do |t|
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "last_name"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "bank_accounts", "clients"
  add_foreign_key "beneficiaries", "bank_accounts"
  add_foreign_key "beneficiaries", "clients"
  add_foreign_key "booking_items", "bookings"
  add_foreign_key "booking_items", "ticket_types"
  add_foreign_key "bookings", "event_customers"
  add_foreign_key "bookings", "events"
  add_foreign_key "events", "event_organizers"
  add_foreign_key "notifications", "clients"
  add_foreign_key "posts", "users"
  add_foreign_key "students", "courses", primary_key: "course_id", name: "fk_course"
  add_foreign_key "ticket_types", "events"
  add_foreign_key "transactions", "bank_accounts", column: "sender_account_id"
  add_foreign_key "transactions", "beneficiaries"
end
