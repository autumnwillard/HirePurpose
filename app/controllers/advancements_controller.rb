class AdvancementsController < ApplicationController
  include JobScoped
  before_action :set_candidate, :require_manager

  def create
    if @candidate.advance(from: params[:round_id], to: params[:next_round_id])
      redirect_to @candidate, notice: "#{@candidate.name} moved to #{@candidate.round.name}."
    else
      redirect_to @candidate, alert: "#{@candidate.name} wasn't moved because something changed. They're in #{@candidate.round.name}."
    end
  end
end
