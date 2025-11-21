require "test_helper"

class StoryTest < ActiveSupport::TestCase
  setup do
    @feed = Feed.create!(name: "Test Feed", url: "https://example.com/feed")
  end

  test "should be valid with valid attributes" do
    story = Story.new(
      feed: @feed,
      title: "Test Story"
    )
    assert story.valid?
  end

  test "should require title" do
    story = Story.new(feed: @feed)
    assert_not story.valid?
    assert_includes story.errors[:title], "can't be blank"
  end

  test "should require feed" do
    story = Story.new(title: "Test Story")
    assert_not story.valid?
    assert_includes story.errors[:feed], "must exist"
  end

  test "should belong to feed" do
    story = Story.create!(feed: @feed, title: "Test Story")
    assert_respond_to story, :feed
    assert_equal @feed, story.feed
  end

  test "should require unique guid per feed" do
    Story.create!(feed: @feed, title: "Story 1", guid: "unique-guid")
    story = Story.new(feed: @feed, title: "Story 2", guid: "unique-guid")
    assert_not story.valid?
    assert_includes story.errors[:guid], "has already been taken"
  end

  test "should allow same guid across different feeds" do
    other_feed = Feed.create!(name: "Other Feed", url: "https://example.com/other")

    Story.create!(feed: @feed, title: "Story 1", guid: "shared-guid")
    story = Story.new(feed: other_feed, title: "Story 2", guid: "shared-guid")
    assert story.valid?
  end

  test "should allow nil guid" do
    story = Story.new(feed: @feed, title: "Story without GUID")
    assert story.valid?
  end

  test "recent scope should order by published_at desc" do
    story1 = Story.create!(feed: @feed, title: "Older", published_at: 2.days.ago)
    story2 = Story.create!(feed: @feed, title: "Newer", published_at: 1.day.ago)

    recent_stories = Story.recent
    assert_equal story2, recent_stories.first
    assert_equal story1, recent_stories.second
  end

  test "published scope should return stories with published_at" do
    published_story = Story.create!(feed: @feed, title: "Published", published_at: 1.day.ago)
    unpublished_story = Story.create!(feed: @feed, title: "Unpublished")

    published_stories = Story.published
    assert_includes published_stories, published_story
    assert_not_includes published_stories, unpublished_story
  end
end
