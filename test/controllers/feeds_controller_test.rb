require "test_helper"

class FeedsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @feed = Feed.create!(
      name: "Hacker News",
      url: "https://news.ycombinator.com/rss",
      description: "Latest tech news"
    )
  end

  test "should get index" do
    get feeds_url
    assert_response :success
    assert_select "h1", /RSS Feeds/i
  end

  test "should get new" do
    get new_feed_url
    assert_response :success
    assert_select "h1", /Add New Feed/i
  end

  test "should create feed" do
    assert_difference("Feed.count", 1) do
      post feeds_url, params: {
        feed: {
          name: "New Feed",
          url: "https://example.com/feed",
          description: "A test feed"
        }
      }
    end

    assert_redirected_to feed_url(Feed.last)
    follow_redirect!
    assert_response :success
  end

  test "should not create feed with invalid attributes" do
    assert_no_difference("Feed.count") do
      post feeds_url, params: {
        feed: {
          name: "",
          url: ""
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "should show feed" do
    get feed_url(@feed)
    assert_response :success
    assert_select "h1", @feed.name
  end

  test "should get edit" do
    get edit_feed_url(@feed)
    assert_response :success
    assert_select "h1", /Edit Feed/i
  end

  test "should update feed" do
    patch feed_url(@feed), params: {
      feed: {
        name: "Updated Name",
        description: "Updated description"
      }
    }

    assert_redirected_to feed_url(@feed)
    @feed.reload
    assert_equal "Updated Name", @feed.name
    assert_equal "Updated description", @feed.description
  end

  test "should not update feed with invalid attributes" do
    patch feed_url(@feed), params: {
      feed: {
        name: "",
        url: "invalid-url"
      }
    }

    assert_response :unprocessable_entity
    @feed.reload
    assert_equal "Hacker News", @feed.name
  end

  test "should destroy feed" do
    assert_difference("Feed.count", -1) do
      delete feed_url(@feed)
    end

    assert_redirected_to feeds_url
  end
end
