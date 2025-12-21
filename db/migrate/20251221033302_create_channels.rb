class CreateChannels < ActiveRecord::Migration[8.0]
  def change
    create_table :channels do |t|
      t.string :name, null: false
      t.string :channel_id, null: false
      t.string :rss_url, null: false

      t.timestamps
    end
    add_index :channels, :channel_id, unique: true
  end
end
