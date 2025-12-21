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

  def update
    @video = Video.find(params[:id])

    if params[:watch_status].present?
      @video.update(watch_status: params[:watch_status])
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to videos_path }
    end
  end
end
