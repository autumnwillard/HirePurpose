class MembersController < ApplicationController
  include JobScoped
  before_action :set_managed_job
  before_action :set_member, only: %i[ update destroy ]
  rate_limit to: 30, within: 10.minutes, only: :create, by: -> { Current.user.id }, with: -> { redirect_to job_members_path(params[:job_id]), alert: "That's a lot of invitations. Try again in a few minutes." }

  def index
    @invitation = Invitation.new(role: :panelist, round_ids: @job.rounds.first(1).map(&:id))
  end

  # People already in the company are added right away. Everyone else gets an email.
  def create
    @invitation = @job.invitations.new(invitation_params.merge(invited_by: Current.user))
    @invitation.round_ids = @job.rounds.where(id: @invitation.round_ids).ids

    if (user = @job.account.users.find_by(email_address: @invitation.email_address))
      add_colleague(user)
    elsif replace_invitation
      InvitationsMailer.invite(@invitation).deliver_later
      redirect_to job_members_path(@job), notice: "Invitation sent to #{@invitation.email_address}."
    else
      render :index, status: :unprocessable_entity
    end
  end

  def update
    if @member.update(role: params.expect(member: [ :role ])[:role])
      redirect_to after_change_path, notice: "Role changed."
    else
      redirect_to job_members_path(@job), alert: @member.errors.full_messages.to_sentence
    end
  end

  def destroy
    if @member.destroy
      redirect_to after_change_path, notice: "#{@member.user.name} was removed from this job."
    else
      redirect_to job_members_path(@job), alert: @member.errors.full_messages.to_sentence
    end
  end

  private
    def set_member
      @member = @job.job_members.find(params[:id])
    end

    def invitation_params
      params.expect(invitation: [ :email_address, :role, round_ids: [] ])
    end

    # Inviting someone again starts a fresh 14 days and turns off the old link.
    def replace_invitation
      @invitation.transaction do
        @job.invitations.pending.where(email_address: @invitation.email_address).destroy_all
        @invitation.save || raise(ActiveRecord::Rollback)
      end
    end

    def add_colleague(user)
      if @job.job_members.exists?(user: user)
        redirect_to job_members_path(@job), alert: "#{user.name} is already on this job."
      elsif JobMember.roles.key?(@invitation.role)
        @job.add_member(user, role: @invitation.role, round_ids: @invitation.round_ids)
        redirect_to job_members_path(@job), notice: "#{user.name} was added."
      else
        redirect_to job_members_path(@job), alert: "Pick a role."
      end
    end

    # Managers can step down or leave, which takes this page away from them.
    def after_change_path
      @job.managed_by?(Current.user) ? job_members_path(@job) : root_path
    end
end
