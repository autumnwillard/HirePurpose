class CandidatesController < ApplicationController
  include JobScoped
  before_action :set_managed_job, only: %i[ new create ]
  before_action :set_candidate, except: %i[ new create ]
  before_action :require_manager, only: %i[ edit update destroy ]

  def show
    @feedback = access.submitted_for(@candidate).group_by(&:round)
    @other_jobs = Current.user.managed_jobs.where.not(id: @job.id).order(:title) if access.manager?
  end

  def new
    @candidate = @job.candidates.new
  end

  def create
    @candidate = @job.candidates.new(candidate_params.merge(round: @job.rounds.first))

    if @candidate.save
      redirect_to @job, notice: "#{@candidate.name} was added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @candidate.update(candidate_params)
      redirect_to @candidate, notice: "Candidate saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if params[:confirmation].to_s.strip.downcase != "delete"
      redirect_to @candidate, alert: "Type “delete” to confirm."
    elsif @candidate.job.exclusively { @candidate.destroy }
      redirect_to @job, notice: "#{@candidate.name} was deleted."
    else
      redirect_to @candidate, alert: @candidate.errors.full_messages.to_sentence
    end
  end

  private
    def set_candidate
      params[:candidate_id] = params[:id]
      super
    end

    # Leaves out file fields with no new file, so saving doesn't remove one.
    def candidate_params
      params.expect(candidate: %i[ name email phone linkedin_url portfolio_url resume cover_letter ])
        .reject { |key, value| key.in?(%w[ resume cover_letter ]) && !value.is_a?(ActionDispatch::Http::UploadedFile) }
    end
end
