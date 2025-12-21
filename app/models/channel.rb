class Channel < ApplicationRecord
  has_many :videos, dependent: :destroy

  validates :name, presence: true
  validates :channel_id, presence: true, uniqueness: true
  validates :rss_url, presence: true

  before_validation :generate_rss_url, if: -> { channel_id.present? && rss_url.blank? }
  after_create :fetch_videos_async

  def fetch_videos
    FetchVideosJob.perform_now(id)
  end

  private

  def generate_rss_url
    self.rss_url = "https://www.youtube.com/feeds/videos.xml?channel_id=#{channel_id}"
  end

  def fetch_videos_async
    FetchVideosJob.perform_later(id)
  end
end
