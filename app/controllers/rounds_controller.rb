class RoundsController < ApplicationController
  include JobScoped
  before_action :set_managed_job
  before_action :set_round, only: %i[ update destroy move ]

  def index
    @new_round = Round.new
  end

  def create
    @round = @job.rounds.new(name: round_params[:name], position: @job.rounds.maximum(:position).to_i + 1)
    save_round "Round added."
  end

  def update
    @round.name = round_params[:name]
    save_round "Round saved."
  end

  def destroy
    if @round.destroy
      redirect_to job_rounds_path(@job), notice: "Round removed."
    else
      redirect_to job_rounds_path(@job), alert: @round.errors.full_messages.to_sentence
    end
  end

  def move
    @round.move(params[:direction] == "up" ? -1 : 1)
    redirect_to job_rounds_path(@job)
  end

  private
    def set_round
      @round = @job.rounds.find(params[:id])
    end

    def round_params
      params.expect(round: [ :name, :sharing, user_ids: [], viewer_round_ids: [] ])
    end

    # Looks people and rounds up through the job, so nothing outside it can be added.
    def save_round(notice)
      saved = Round.transaction do
        @round.save && @round.update(
          reviewers: @job.users.where(id: round_params[:user_ids]),
          viewer_rounds: round_params[:sharing] == "shared" ? @job.rounds.reload.where(id: round_params[:viewer_round_ids]) : []
        )
      end

      if saved
        redirect_to job_rounds_path(@job), notice: notice
      else
        redirect_to job_rounds_path(@job), alert: @round.errors.full_messages.to_sentence
      end
    end
end
