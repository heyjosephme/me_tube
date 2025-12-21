class FetchAllVideosJob < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "Fetching videos for all channels"

    Channel.find_each do |channel|
      FetchVideosJob.perform_later(channel.id)
    end

    Rails.logger.info "Queued video fetch jobs for #{Channel.count} channels"
  end
end
