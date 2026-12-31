class AdvancementsController < ApplicationController
  include JobScoped
  before_action :set_candidate, :require_manager

  def create
    if @candidate.advance(from: params[:round_id], to: params[:next_round_id])
      flash[:moved_id] = @candidate.id
      redirect_to page_they_came_from, notice: "#{@candidate.name} moved to #{@candidate.round.name}."
    else
      redirect_to page_they_came_from, alert: "#{@candidate.name} wasn't moved because something changed. They're in #{@candidate.round.name}."
    end
  end
end
