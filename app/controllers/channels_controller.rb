class ChannelsController < ApplicationController
  def index
    @channels = Channel.includes(:videos).all
  end

  def new
    @channel = Channel.new
  end

  def create
    @channel = Channel.new(channel_params)

    if @channel.save
      redirect_to channels_path, notice: "Channel added successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @channel = Channel.find(params[:id])
    @channel.destroy
    redirect_to channels_path, notice: "Channel deleted successfully!"
  end

  def mark_all_watched
    @channel = Channel.find(params[:id])
    @channel.videos.unwatched.update_all(watch_status: :watched)
    redirect_to videos_path(channel_id: @channel.id), notice: "All videos marked as watched for #{@channel.name}!"
  end

  def bulk_new
  end

  def bulk_create
    urls = params[:urls].to_s.split("\n").map(&:strip).reject(&:blank?)

    @results = {
      success: [],
      failed: [],
      duplicates: []
    }

    urls.each do |url|
      channel = Channel.new(channel_id: url)

      if channel.save
        @results[:success] << { url: url, name: channel.name }
      elsif channel.errors[:channel_id].any? { |e| e.include?("has already been taken") }
        @results[:duplicates] << { url: url, error: "Already exists" }
      else
        @results[:failed] << { url: url, errors: channel.errors.full_messages }
      end
    end

    render :bulk_results
  end

  private

  def channel_params
    params.require(:channel).permit(:name, :channel_id)
  end
end
