class InvitationsController < ApplicationController
  include JobScoped
  before_action :set_managed_job

  def destroy
    @job.invitations.pending.find(params[:id]).destroy!
    redirect_to job_members_path(@job), notice: "Invitation canceled."
  end
end
