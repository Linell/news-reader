require "test_helper"

class StoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @feed = Feed.create!(
      name: "Test Feed",
      url: "https://example.com/feed"
    )
    @story = @feed.stories.create!(
      title: "Test Story",
      url: "https://example.com/story",
      content: "Story content",
      published_at: 1.day.ago,
      author: "Test Author"
    )
  end

  test "should get index" do
    get stories_url
    assert_response :success
    assert_select "h1", /All Stories/i
  end

  test "should show story" do
    get story_url(@story)
    assert_response :success
    assert_select "h1", @story.title
  end

  test "index should display story titles" do
    get stories_url
    assert_response :success
    assert_select "h2", @story.title
  end

  test "show should display story details" do
    get story_url(@story)
    assert_response :success
    assert_match @story.title, response.body
    assert_match @story.author, response.body
  end
end
