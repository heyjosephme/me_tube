class Channel < ApplicationRecord
  has_many :videos, dependent: :destroy

  validates :name, presence: true
  validates :channel_id, presence: true, uniqueness: true
  validates :rss_url, presence: true

  before_validation :generate_rss_url, if: -> { channel_id.present? && rss_url.blank? }

  private

  def generate_rss_url
    self.rss_url = "https://www.youtube.com/feeds/videos.xml?channel_id=#{channel_id}"
  end
end
