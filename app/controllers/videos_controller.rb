class VideosController < ApplicationController
  def index
    @videos = Video.includes(:channel).recent

    # Filter by channel
    if params[:channel_id].present?
      @videos = @videos.where(channel_id: params[:channel_id])
    end

    # Filter by watch status
    if params[:status].present?
      @videos = @videos.public_send(params[:status])
    end

    @channels = Channel.all
  end
end
