class HomeController < ApplicationController
  def index
    @title = "__TITLE__"
  end

  def health
    render json: { status: "ok" }
  end
end
