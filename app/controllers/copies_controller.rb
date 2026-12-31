class CopiesController < ApplicationController
  include JobScoped
  before_action :set_candidate, :require_manager

  def create
    copy = @candidate.copy_to(Current.user.managed_jobs.find(params[:other_job_id]))
    redirect_to copy, notice: "#{copy.name} was copied to #{copy.job.title}."
  end
end
