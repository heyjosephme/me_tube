class CreateVideos < ActiveRecord::Migration[8.0]
  def change
    create_table :videos do |t|
      t.string :title, null: false
      t.string :video_id, null: false
      t.datetime :published_at, null: false
      t.string :thumbnail_url
      t.references :channel, null: false, foreign_key: true
      t.integer :watch_status, default: 0, null: false

      t.timestamps
    end
    add_index :videos, :video_id, unique: true
    add_index :videos, :published_at
    add_index :videos, :watch_status
  end
end
