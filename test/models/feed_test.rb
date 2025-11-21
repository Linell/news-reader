require "test_helper"

class FeedTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    feed = Feed.new(
      name: "Hacker News",
      url: "https://news.ycombinator.com/rss"
    )
    assert feed.valid?
  end

  test "should require name" do
    feed = Feed.new(url: "https://example.com/feed")
    assert_not feed.valid?
    assert_includes feed.errors[:name], "can't be blank"
  end

  test "should require url" do
    feed = Feed.new(name: "Test Feed")
    assert_not feed.valid?
    assert_includes feed.errors[:url], "can't be blank"
  end

  test "should require unique url" do
    Feed.create!(name: "Feed 1", url: "https://example.com/feed")
    feed = Feed.new(name: "Feed 2", url: "https://example.com/feed")
    assert_not feed.valid?
    assert_includes feed.errors[:url], "has already been taken"
  end

  test "should require valid url format" do
    feed = Feed.new(name: "Test Feed", url: "not-a-valid-url")
    assert_not feed.valid?
    assert_includes feed.errors[:url], "must be a valid URL"
  end

  test "should accept http and https urls" do
    http_feed = Feed.new(name: "HTTP Feed", url: "http://example.com/feed")
    assert http_feed.valid?

    https_feed = Feed.new(name: "HTTPS Feed", url: "https://example.com/feed")
    assert https_feed.valid?
  end

  test "should have many stories" do
    feed = Feed.create!(name: "Test Feed", url: "https://example.com/feed")
    assert_respond_to feed, :stories
  end

  test "should destroy associated stories when destroyed" do
    feed = Feed.create!(name: "Test Feed", url: "https://example.com/feed")
    story = feed.stories.create!(title: "Test Story")

    assert_difference "Story.count", -1 do
      feed.destroy
    end
  end

  test "recently_fetched scope should return feeds with last_fetched_at" do
    recent_feed = Feed.create!(
      name: "Recent Feed",
      url: "https://example.com/recent",
      last_fetched_at: 1.hour.ago
    )
    never_fetched = Feed.create!(
      name: "Never Fetched",
      url: "https://example.com/never"
    )

    recently_fetched = Feed.recently_fetched
    assert_includes recently_fetched, recent_feed
    assert_not_includes recently_fetched, never_fetched
  end

  test "never_fetched scope should return feeds without last_fetched_at" do
    recent_feed = Feed.create!(
      name: "Recent Feed",
      url: "https://example.com/recent",
      last_fetched_at: 1.hour.ago
    )
    never_fetched = Feed.create!(
      name: "Never Fetched",
      url: "https://example.com/never"
    )

    never_fetched_feeds = Feed.never_fetched
    assert_includes never_fetched_feeds, never_fetched
    assert_not_includes never_fetched_feeds, recent_feed
  end
end
