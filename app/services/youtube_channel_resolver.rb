require "open-uri"

class YoutubeChannelResolver
  class ResolutionError < StandardError; end

  def self.resolve(input)
    new(input).resolve
  end

  def initialize(input)
    @input = input.to_s.strip
    @channel_id = nil
    @channel_name = nil
  end

  def resolve
    # If it's already a channel ID (24 chars starting with UC)
    if channel_id?(@input)
      @channel_id = @input
      # Try to fetch name for direct channel ID
      fetch_channel_metadata(@input)
      return { channel_id: @channel_id, channel_name: @channel_name }
    end

    # Parse URL and extract identifier
    identifier = parse_url(@input)

    # If we got a channel ID from the URL, use it
    if channel_id?(identifier)
      @channel_id = identifier
      fetch_channel_metadata(identifier)
      return { channel_id: @channel_id, channel_name: @channel_name }
    end

    # Otherwise, we need to resolve @username or /c/ URL to channel ID
    resolve_from_page(identifier)
    { channel_id: @channel_id, channel_name: @channel_name }
  rescue StandardError => e
    raise ResolutionError, "Could not resolve YouTube channel: #{e.message}"
  end

  private

  def channel_id?(str)
    str =~ /^UC[\w-]{22}$/
  end

  def parse_url(input)
    # If it doesn't look like a URL, assume it's a channel ID or @username
    return input unless input.include?("youtube.com") || input.include?("youtu.be")

    uri = URI.parse(input)

    # Extract from different URL patterns
    case uri.path
    when %r{^/channel/([\w-]+)}
      $1  # Channel ID
    when %r{^/@([\w-]+)}
      "@#{$1}"  # @username
    when %r{^/user/([\w-]+)}
      "@#{$1}"  # Old username format
    when %r{^/c/([\w-]+)}
      "@#{$1}"  # Custom URL
    else
      raise ResolutionError, "Unrecognized YouTube URL format"
    end
  end

  def resolve_from_page(identifier)
    # Construct URL from identifier
    url = if identifier.start_with?("@")
      "https://www.youtube.com/#{identifier}"
    else
      "https://www.youtube.com/c/#{identifier}"
    end

    # Fetch the page and extract channel ID and name
    # Add User-Agent to avoid being blocked
    html = URI.open(url, "User-Agent" => "Mozilla/5.0").read

    # Extract channel ID
    if html =~ /"channelId":"(UC[\w-]{22})"/
      @channel_id = $1
    elsif html =~ /"externalId":"(UC[\w-]{22})"/
      @channel_id = $1
    elsif html =~ /channel\/(UC[\w-]{22})/
      @channel_id = $1
    else
      raise ResolutionError, "Could not find channel ID in page"
    end

    # Extract channel name
    extract_channel_name(html)
  end

  def fetch_channel_metadata(channel_id)
    url = "https://www.youtube.com/channel/#{channel_id}"
    html = URI.open(url, "User-Agent" => "Mozilla/5.0").read
    extract_channel_name(html)
  rescue StandardError
    # If we can't fetch metadata, that's okay - name is optional
    @channel_name = nil
  end

  def extract_channel_name(html)
    # Try multiple patterns to find the channel name
    if html =~ /"channelMetadataRenderer":\{[^}]*"title":"([^"]+)"/
      @channel_name = $1
    elsif html =~ /"author":"([^"]+)"/
      @channel_name = $1
    elsif html =~ /<meta\s+property="og:title"\s+content="([^"]+)"/
      @channel_name = $1
    end
  end
end
