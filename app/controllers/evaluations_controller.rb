class EvaluationsController < ApplicationController
  include JobScoped

  def show
    @evaluation = Evaluation.submitted.find(params[:id])
    @candidate = @evaluation.candidate
    @job = @candidate.job
    raise ActiveRecord::RecordNotFound unless access.can_see?(@evaluation)
  end
end
