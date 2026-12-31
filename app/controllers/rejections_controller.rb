class RejectionsController < ApplicationController
  include JobScoped
  before_action :set_candidate, :require_manager

  def create
    @candidate.reject!
    redirect_to @job, notice: "#{@candidate.name} was moved to Rejected."
  end

  def destroy
    @candidate.restore!
    redirect_to page_they_came_from, notice: "#{@candidate.name} is back in #{@candidate.round.name}."
  end
end
