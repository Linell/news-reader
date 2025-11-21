class Feed < ApplicationRecord
  has_many :stories, dependent: :destroy

  validates :name, presence: true
  validates :url, presence: true, uniqueness: true, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]), message: "must be a valid URL" }

  scope :recently_fetched, -> { where.not(last_fetched_at: nil).order(last_fetched_at: :desc) }
  scope :never_fetched, -> { where(last_fetched_at: nil) }

  def parsed_feed
    RSS::Praser.parse(fetch_feed)
  end

  def fetch_feed
    URI.open(feed.url).read
  end
end
