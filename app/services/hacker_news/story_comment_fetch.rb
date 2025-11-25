module HackerNews
  API_BASE = "https://hacker-news.firebaseio.com/v0"

  class Item
    attr_reader :id

    def initialize(id:)
      @id = id
    end

    def title
      fetch&.dig("title")
    end

    def text
      fetch&.dig("text")
    end

    def author
      fetch&.dig("by")
    end

    def time
      timestamp = fetch&.dig("time")
      return nil unless timestamp

      Time.at(timestamp)
    end

    def score
      fetch&.dig("score")
    end

    def type
      fetch&.dig("type")
    end

    def deleted?
      fetch&.dig("deleted") == true
    end

    def dead?
      fetch&.dig("dead") == true
    end

    def children
      @children ||= build_children
    end

    def fetch
      @fetch ||= fetch!
    end

    def fetch_tree
      fetch
      children.each(&:fetch_tree)
      self
    end

    private

    def build_children
      kids = fetch&.dig("kids")
      return [] if kids.nil? || kids.empty?

      kids.filter_map do |kid_id|
        Item.new(id: kid_id)
      end
    end

    def fetch!
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      request = Net::HTTP::Get.new(uri.request_uri)
      response = http.request(request)

      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      else
        raise FetchError, "HTTP #{response.code} #{response.message} for item #{id}"
      end
    rescue JSON::ParserError => e
      raise FetchError, "Invalid JSON for item #{id}: #{e.message}"
    rescue Net::OpenTimeout, Net::ReadTimeout => e
      raise FetchError, "Timeout for item #{id}: #{e.message}"
    rescue SocketError, Errno::ECONNREFUSED => e
      raise FetchError, "Network error for item #{id}: #{e.message}"
    end

    def uri
      @uri ||= URI.parse("#{API_BASE}/item/#{id}.json")
    end
  end

  class FetchError < StandardError; end

  class StoryCommentFetch
    def initialize(story:)
      @story = story
    end

    def fetch_story_comments
      return nil unless item

      item.fetch_tree
    end

    def to_markdown
      fetch_story_comments
      return "" unless item

      lines = []
      lines << "# #{item.title}" if item.title
      lines << ""
      lines << render_comments(item.children, depth: 0)
      lines.join("\n").strip
    end

    private

    attr_reader :story

    def item
      @item ||= build_item
    end

    def build_item
      return nil unless story.content

      match = story.content.match(/item\?id=(\d+)/)
      return nil unless match

      Item.new(id: match[1].to_i)
    end

    def render_comments(comments, depth:)
      comments.filter_map do |comment|
        next if comment.deleted? || comment.dead?

        indent = "  " * depth
        author = comment.author || "unknown"
        text = format_comment_text(comment.text)

        lines = ["#{indent}- **#{author}**: #{text}"]

        if comment.children.any?
          lines << render_comments(comment.children, depth: depth + 1)
        end

        lines.join("\n")
      end.join("\n")
    end

    def format_comment_text(html)
      return "" if html.nil?

      text = html.dup
      text.gsub!(/<p>/, "\n\n")
      text.gsub!(/<br\s*\/?>/, "\n")
      text.gsub!(/<code>/, "`")
      text.gsub!(/<\/code>/, "`")
      text.gsub!(/<pre>/, "\n```\n")
      text.gsub!(/<\/pre>/, "\n```\n")
      text.gsub!(/<a\s+href="([^"]+)"[^>]*>([^<]*)<\/a>/) { "[#{$2}](#{$1})" }
      text.gsub!(/<[^>]+>/, "")
      text.gsub!(/&amp;/, "&")
      text.gsub!(/&lt;/, "<")
      text.gsub!(/&gt;/, ">")
      text.gsub!(/&quot;/, '"')
      text.gsub!(/&#x27;/, "'")
      text.gsub!(/&#39;/, "'")
      text.gsub!(/\n{3,}/, "\n\n")
      text.strip.gsub(/\n/, " ") # Flatten to single line for bullet point
    end
  end
end
