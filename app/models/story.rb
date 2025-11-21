class Story < ApplicationRecord
  belongs_to :feed

  validates :title, presence: true
  validates :guid, uniqueness: { scope: :feed_id }, allow_nil: true

  scope :recent, -> { order(published_at: :desc) }
  scope :published, -> { where.not(published_at: nil) }
end
