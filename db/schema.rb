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

ActiveRecord::Schema[7.2].define(version: 2025_11_21_034345) do
  create_table "feeds", force: :cascade do |t|
    t.string "name", null: false
    t.string "url", null: false
    t.text "description"
    t.datetime "last_fetched_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["url"], name: "index_feeds_on_url", unique: true
  end

  create_table "stories", force: :cascade do |t|
    t.integer "feed_id", null: false
    t.string "title", null: false
    t.string "url"
    t.text "content"
    t.datetime "published_at"
    t.string "guid"
    t.string "author"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["feed_id", "guid"], name: "index_stories_on_feed_id_and_guid", unique: true
    t.index ["feed_id"], name: "index_stories_on_feed_id"
    t.index ["published_at"], name: "index_stories_on_published_at"
  end

  add_foreign_key "stories", "feeds"
end
