require "open-uri"

class YoutubeChannelResolver
  class ResolutionError < StandardError; end

  def self.resolve(input)
    new(input).resolve
  end

  def initialize(input)
    @input = input.to_s.strip
  end

  def resolve
    # If it's already a channel ID (24 chars starting with UC)
    return @input if channel_id?(@input)

    # Parse URL and extract identifier
    identifier = parse_url(@input)

    # If we got a channel ID from the URL, return it
    return identifier if channel_id?(identifier)

    # Otherwise, we need to resolve @username or /c/ URL to channel ID
    resolve_from_page(identifier)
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

    # Fetch the page and extract channel ID
    # Add User-Agent to avoid being blocked
    html = URI.open(url, "User-Agent" => "Mozilla/5.0").read

    # Look for channel ID in the HTML
    # YouTube embeds it in various places, this regex catches most formats
    if html =~ /"channelId":"(UC[\w-]{22})"/
      $1
    elsif html =~ /"externalId":"(UC[\w-]{22})"/
      $1
    elsif html =~ /channel\/(UC[\w-]{22})/
      $1
    else
      raise ResolutionError, "Could not find channel ID in page"
    end
  end
end
