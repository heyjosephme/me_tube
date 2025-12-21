require "rss"
require "open-uri"

class FetchVideosJob < ApplicationJob
  queue_as :default

  def perform(channel_id)
    channel = Channel.find(channel_id)

    Rails.logger.info "Fetching videos for channel: #{channel.name}"

    feed = fetch_feed(channel.rss_url)
    parse_and_save_videos(feed, channel)

    Rails.logger.info "Finished fetching videos for channel: #{channel.name}"
  rescue StandardError => e
    Rails.logger.error "Error fetching videos for channel #{channel_id}: #{e.message}"
    raise
  end

  private

  def fetch_feed(url)
    URI.open(url) do |rss|
      RSS::Parser.parse(rss, false)
    end
  end

  def parse_and_save_videos(feed, channel)
    feed.items.each do |item|
      video_id = extract_video_id(item)
      next unless video_id

      video = channel.videos.find_or_initialize_by(video_id: video_id)

      video.assign_attributes(
        title: item.title&.content || item.title.to_s,
        published_at: item.published&.content || item.updated&.content,
        thumbnail_url: nil
      )

      if video.new_record?
        video.save!
        Rails.logger.info "Created new video: #{video.title}"
      else
        Rails.logger.debug "Video already exists: #{video.title}"
      end
    end
  end

  def extract_video_id(item)
    item.id.content.split(":").last
  end
end
