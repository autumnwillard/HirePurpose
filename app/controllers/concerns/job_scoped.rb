# Loads the job and checks who's asking. Jobs you're not on act as if they don't
# exist, and so do manager pages if you're not a hiring manager.
module JobScoped
  extend ActiveSupport::Concern

  included do
    helper_method :access
  end

  private
    def set_job
      @job = Current.user.jobs.find(params[:job_id])
    end

    def set_managed_job
      @job = Current.user.managed_jobs.find(params[:job_id])
    end

    def set_candidate
      @candidate = Candidate.find(params[:candidate_id])
      @job = @candidate.job
      raise ActiveRecord::RecordNotFound unless access.can_see_candidate?(@candidate)
    end

    # Buttons on the job page and its rejected list bring you back there.
    def page_they_came_from
      case params[:from]
      when "job" then @job
      when "rejected" then job_path(@job, show: "rejected")
      else @candidate
      end
    end

    def require_manager
      raise ActiveRecord::RecordNotFound unless access.manager?
    end

    def access
      @access ||= FeedbackAccess.new(@job, Current.user)
    end
end
