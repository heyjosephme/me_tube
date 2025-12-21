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

ActiveRecord::Schema[8.0].define(version: 2025_12_21_033307) do
  create_table "channels", force: :cascade do |t|
    t.string "name", null: false
    t.string "channel_id", null: false
    t.string "rss_url", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["channel_id"], name: "index_channels_on_channel_id", unique: true
  end

  create_table "videos", force: :cascade do |t|
    t.string "title", null: false
    t.string "video_id", null: false
    t.datetime "published_at", null: false
    t.string "thumbnail_url"
    t.integer "channel_id", null: false
    t.integer "watch_status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["channel_id"], name: "index_videos_on_channel_id"
    t.index ["published_at"], name: "index_videos_on_published_at"
    t.index ["video_id"], name: "index_videos_on_video_id", unique: true
    t.index ["watch_status"], name: "index_videos_on_watch_status"
  end

  add_foreign_key "videos", "channels"
end
