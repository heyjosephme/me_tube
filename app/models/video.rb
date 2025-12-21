class Video < ApplicationRecord
  belongs_to :channel

  enum :watch_status, { unwatched: 0, watched: 1, archived: 2 }, default: :unwatched

  validates :title, presence: true
  validates :video_id, presence: true, uniqueness: true
  validates :published_at, presence: true

  scope :recent, -> { order(published_at: :desc) }
  scope :unwatched, -> { where(watch_status: :unwatched) }
  scope :watched, -> { where(watch_status: :watched) }
  scope :archived, -> { where(watch_status: :archived) }

  def youtube_url
    "https://www.youtube.com/watch?v=#{video_id}"
  end

  def thumbnail_url
    super.presence || "https://i.ytimg.com/vi/#{video_id}/mqdefault.jpg"
  end
end
