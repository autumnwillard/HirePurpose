class JobsController < ApplicationController
  include JobScoped
  before_action :set_managed_job, only: %i[ edit update ]

  def show
    @job = Current.user.jobs.find(params[:id])
    @rejected = access.ranked(access.candidates.select(&:rejected?))
    @showing_rejected = params[:show] == "rejected"
    @groups = @showing_rejected ? @rejected.group_by(&:round).sort_by { |round, _| round.position } : access.board
    @next_rounds = @job.rounds.each_cons(2).to_h
  end

  def new
    names = [ "Skills", "Experience", "Communication" ]
    metrics = names.zip(Metric.even_weights(names.size)).map { |name, weight| { name: name, weight: weight } }
    @job = Job.build_for(Current.user, { metrics_attributes: metrics })
  end

  def create
    @job = Job.build_for(Current.user, job_params, round_names: params.permit(round_names: [])[:round_names].to_a)

    if @job.save
      redirect_to job_members_path(@job), notice: "Job created. Now invite the people who'll give feedback."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @job.exclusively { @job.update(job_params) }
      redirect_to @job, notice: "Job saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def set_managed_job
      @job = Current.user.managed_jobs.find(params[:id])
    end

    def job_params
      params.expect(job: [ :title, :description, metrics_attributes: [ [ :id, :name, :weight, :_destroy,
        questions_attributes: [ [ :id, :text, :required, :_destroy ] ] ] ] ])
    end
end
