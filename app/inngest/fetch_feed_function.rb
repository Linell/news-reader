class FetchFeedFunction < Inngest::Function
  trigger event: "rss_feeds/fetch"

  def perform(event, context)
    feed = Feed.find(event.data["value"])
    return unless feed

    feed.parsed_feed.items.each do |item|
      story = feed.stories.find_or_initialize_by(guid: item.guid&.content || item.link)

      story.assign_attributes(
        title: item.title || story.title,
        url: item.link || story.link,
        content: item.description || item.content_encoded || story.content,
        published_at: item.pubDate || item.dc_date || story.published_at,
        author: item.author || item.dc_creator || story.author
      )

      story.save
    end

    feed.update!(last_fetched_at: Time.current)
  end
end
