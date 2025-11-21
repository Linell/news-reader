class FetchFeedFunction < Inngest::Function
  trigger event: "rss_feeds/fetch"

  def perform(event, context)
    puts "Fetching Feeds"
    true
  end
end
