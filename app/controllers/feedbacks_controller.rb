# The signed-in reviewer's own feedback for the candidate's current round.
class FeedbacksController < ApplicationController
  include JobScoped
  before_action :set_candidate
  before_action :require_open_feedback
  before_action :set_evaluation

  def edit
  end

  def update
    @evaluation.save_draft(status: feedback[:status], overall_note: feedback[:overall_note],
      scores: feedback[:scores].to_h, answers: feedback[:answers].to_h)

    if params[:submit].nil?
      redirect_to root_path, notice: "Draft saved. Only you can see it."
    elsif @evaluation.submit
      redirect_to @candidate, notice: "Feedback submitted."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    # The form carries its round, so feedback written before the candidate moved
    # on can't land in the wrong round.
    def require_open_feedback
      moved_on = params[:round_id].present? && params[:round_id].to_i != @candidate.round_id
      return if access.can_give_feedback?(@candidate) && !moved_on

      redirect_to @candidate, alert: moved_on ? "#{@candidate.name} has moved to another round, so this feedback wasn't saved." : "There's no feedback to give here right now."
    end

    def set_evaluation
      @evaluation = @candidate.evaluations.find_or_initialize_by(user: Current.user, round: @candidate.round)
    end

    def feedback
      @feedback ||= params.require(:feedback).permit(:status, :overall_note, scores: {}, answers: {})
    end
end
