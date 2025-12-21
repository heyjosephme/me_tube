class Channel < ApplicationRecord
  has_many :videos, dependent: :destroy

  validates :channel_id, presence: true, uniqueness: true
  validates :rss_url, presence: true
  validate :ensure_name_present

  before_validation :resolve_channel_id
  before_validation :generate_rss_url, if: -> { channel_id.present? && rss_url.blank? }
  after_create :fetch_videos_async

  def fetch_videos
    FetchVideosJob.perform_now(id)
  end

  private

  def resolve_channel_id
    return if channel_id.blank?

    # If user provided a URL or @username, resolve it to channel ID
    result = YoutubeChannelResolver.resolve(channel_id)
    self.channel_id = result[:channel_id]

    # Auto-fill name if it's blank and we got one from YouTube
    if name.blank? && result[:channel_name].present?
      self.name = result[:channel_name]
    end
  rescue YoutubeChannelResolver::ResolutionError => e
    errors.add(:channel_id, e.message)
  end

  def generate_rss_url
    self.rss_url = "https://www.youtube.com/feeds/videos.xml?channel_id=#{channel_id}"
  end

  def fetch_videos_async
    FetchVideosJob.perform_later(id)
  end

  def ensure_name_present
    if name.blank?
      errors.add(:name, "could not be auto-filled from YouTube. Please provide a name manually.")
    end
  end
end
