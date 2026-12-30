# The signed-in reviewer's own feedback for the candidate's current round.
class FeedbacksController < ApplicationController
  include JobScoped
  before_action :set_candidate
  before_action :require_open_feedback, only: :edit

  def edit
    set_evaluation
  end

  # Checks and saves in one locked step, so nothing can be submitted, advanced
  # or reassigned in between.
  def update
    submitted = @job.exclusively do
      @candidate.reload
      @access = nil
      require_open_feedback
      next if performed?

      set_evaluation
      @evaluation.save_draft(status: feedback[:status], overall_note: feedback[:overall_note],
        scores: feedback[:scores].to_h, answers: feedback[:answers].to_h)
      @evaluation.submit if params[:submit]
    end
    return if performed?

    if params[:submit].nil?
      redirect_to root_path, notice: "Draft saved. Only you can see it."
    elsif submitted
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
      @feedback ||= begin
        metrics = @job.metrics.includes(:questions)
        params.expect(feedback: [ :status, :overall_note,
          scores: metrics.to_h { |metric| [ metric.id.to_s, [ :value, :note ] ] },
          answers: metrics.flat_map(&:questions).map { |question| question.id.to_s } ])
      end
    end
end
