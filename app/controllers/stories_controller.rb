class StoriesController < ApplicationController
  before_action :set_story, only: [:show]

  def index
    @stories = Story.includes(:feed).recent.limit(100)
  end

  def show
  end

  private

  def set_story
    @story = Story.find(params[:id])
  end
end
