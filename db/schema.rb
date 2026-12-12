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

ActiveRecord::Schema[7.2].define(version: 2026_12_02_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "activities", force: :cascade do |t|
    t.string "title", null: false
    t.datetime "start_time", precision: nil, null: false
    t.datetime "end_time", precision: nil, null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "price_list_id", null: false
    t.bigint "created_by_id", null: false
    t.bigint "locked_by_id"
    t.index ["created_by_id"], name: "index_activities_on_created_by_id"
    t.index ["locked_by_id"], name: "index_activities_on_locked_by_id"
    t.index ["price_list_id"], name: "index_activities_on_price_list_id"
  end

  create_table "credit_mutations", force: :cascade do |t|
    t.string "description", null: false
    t.bigint "user_id", null: false
    t.bigint "activity_id"
    t.decimal "amount", precision: 8, scale: 2, null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "created_by_id", null: false
    t.index ["activity_id"], name: "index_credit_mutations_on_activity_id"
    t.index ["created_by_id"], name: "index_credit_mutations_on_created_by_id"
    t.index ["user_id"], name: "index_credit_mutations_on_user_id"
    t.check_constraint "amount <= 5000::numeric", name: "credit_mutations_amount_check"
  end

  create_table "invoice_rows", force: :cascade do |t|
    t.bigint "invoice_id", null: false
    t.string "name", null: false
    t.integer "amount", null: false
    t.decimal "price", precision: 8, scale: 2, null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_invoice_rows_on_invoice_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.string "human_id", null: false
    t.bigint "user_id", null: false
    t.bigint "activity_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "email_override"
    t.string "name_override"
    t.string "token"
    t.string "booking_number"
    t.index ["activity_id"], name: "index_invoices_on_activity_id"
    t.index ["token"], name: "index_invoices_on_token", unique: true
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "order_rows", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "product_id", null: false
    t.integer "product_count", null: false
    t.decimal "price_per_product", precision: 8, scale: 2, null: false
    t.datetime "deleted_at", precision: nil
    t.index ["order_id"], name: "index_order_rows_on_order_id"
    t.index ["product_id"], name: "index_order_rows_on_product_id"
    t.check_constraint "price_per_product > 0::numeric", name: "order_rows_price_per_product_check"
    t.check_constraint "product_count >= 0", name: "order_rows_product_count_check"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "activity_id", null: false
    t.bigint "user_id"
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "created_by_id", null: false
    t.boolean "paid_with_cash", default: false, null: false
    t.boolean "paid_with_pin", default: false, null: false
    t.decimal "order_total", precision: 8, scale: 2
    t.index ["activity_id"], name: "index_orders_on_activity_id"
    t.index ["created_by_id"], name: "index_orders_on_created_by_id"
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "payments", force: :cascade do |t|
    t.string "mollie_id"
    t.decimal "amount", precision: 8, scale: 2, null: false
    t.integer "status", default: 0, null: false
    t.bigint "user_id"
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "invoice_id"
    t.integer "lock_version"
    t.index ["invoice_id"], name: "index_payments_on_invoice_id"
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "price_lists", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.datetime "archived_at"
    t.integer "grid_size", default: 4
    t.check_constraint "grid_size >= 2 AND grid_size <= 9", name: "price_lists_grid_size_check"
  end

  create_table "product_price_folders", force: :cascade do |t|
    t.bigint "price_list_id", null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.string "color", default: "#6c757d", null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_product_price_folders_on_deleted_at"
    t.index ["price_list_id", "position"], name: "index_product_price_folders_on_price_list_id_and_position"
    t.check_constraint "\"position\" >= 0", name: "product_price_folders_position_check"
  end

  create_table "product_prices", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "price_list_id", null: false
    t.decimal "price", precision: 8, scale: 2, null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "product_price_folder_id"
    t.integer "position", default: 0, null: false
    t.index ["price_list_id", "product_price_folder_id", "position"], name: "index_product_prices_on_folder_and_position"
    t.index ["product_id", "price_list_id", "deleted_at"], name: "index_product_prices_on_product_id_and_price_list_id", unique: true
    t.index ["product_price_folder_id"], name: "index_product_prices_on_product_price_folder_id"
    t.check_constraint "\"position\" >= 0", name: "product_prices_position_check"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "category", default: 0, null: false
    t.string "color", default: "#f8f9fa", null: false
  end

  create_table "roles", force: :cascade do |t|
    t.integer "group_uid"
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "role_type", null: false
  end

  create_table "roles_users", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "role_id", null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["role_id"], name: "index_roles_users_on_role_id"
    t.index ["user_id", "role_id", "created_at"], name: "index_roles_users_on_user_id_and_role_id_and_created_at", unique: true
  end

  create_table "sofia_accounts", force: :cascade do |t|
    t.string "username", null: false
    t.string "password_digest", null: false
    t.bigint "user_id", null: false
    t.string "otp_secret_key"
    t.boolean "otp_enabled", default: false, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sofia_accounts_on_user_id", unique: true
    t.index ["username"], name: "index_sofia_accounts_on_username", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "name", null: false
    t.string "provider"
    t.string "uid"
    t.string "avatar_thumb_url"
    t.string "email"
    t.date "birthday"
    t.boolean "deactivated", default: false, null: false
    t.string "activation_token"
    t.datetime "activation_token_valid_till"
    t.string "sub_provider"
    t.index "lower((email)::text)", name: "index_users_on_lower_email_for_sofia_and_manual", unique: true, where: "((deleted_at IS NULL) AND (email IS NOT NULL) AND ((provider)::text IS DISTINCT FROM 'amber_oauth2'::text))"
    t.index ["sub_provider"], name: "index_users_on_sub_provider"
    t.index ["uid"], name: "index_users_on_uid", unique: true
  end

  create_table "versions", force: :cascade do |t|
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.string "event", null: false
    t.string "whodunnit"
    t.datetime "created_at", precision: nil
    t.jsonb "object"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "activities", "price_lists"
  add_foreign_key "activities", "users", column: "created_by_id"
  add_foreign_key "activities", "users", column: "locked_by_id"
  add_foreign_key "credit_mutations", "activities"
  add_foreign_key "credit_mutations", "users"
  add_foreign_key "credit_mutations", "users", column: "created_by_id"
  add_foreign_key "invoice_rows", "invoices"
  add_foreign_key "invoices", "activities"
  add_foreign_key "invoices", "users"
  add_foreign_key "order_rows", "orders"
  add_foreign_key "order_rows", "products"
  add_foreign_key "orders", "activities"
  add_foreign_key "orders", "users"
  add_foreign_key "orders", "users", column: "created_by_id"
  add_foreign_key "payments", "invoices"
  add_foreign_key "payments", "users"
  add_foreign_key "product_price_folders", "price_lists"
  add_foreign_key "product_prices", "price_lists"
  add_foreign_key "product_prices", "product_price_folders", on_delete: :nullify
  add_foreign_key "product_prices", "products"
  add_foreign_key "roles_users", "roles"
  add_foreign_key "roles_users", "users"
  add_foreign_key "sofia_accounts", "users"
end
