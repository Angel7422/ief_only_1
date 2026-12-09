class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @children = current_user.children
  end
end
