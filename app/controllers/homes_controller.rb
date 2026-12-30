class HomesController < ApplicationController
  def show
    @waiting = Candidate.waiting_on(Current.user).includes(:job, :round).order(:created_at)
    @draft_candidate_ids = Evaluation.draft.where(user: Current.user, candidate: @waiting).pluck(:candidate_id, :round_id)
    @jobs = Current.user.jobs.order(:title)
  end
end
