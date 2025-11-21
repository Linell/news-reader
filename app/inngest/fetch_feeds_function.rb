class FetchFeedsFunction < Inngest::Function
  trigger event: "rss_feeds/fetch_all"
  trigger event: "*/5 0 0 0 0"

  def perform(e, c)
    Feed.all.each do |feed|
      c.step.send_event("fetch-feed", {
        name: "rss_feeds/fetch",
        data: { id: feed.id }
      })
    end
  end
end
