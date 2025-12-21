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

  private

  def channel_params
    params.require(:channel).permit(:name, :channel_id)
  end
end
