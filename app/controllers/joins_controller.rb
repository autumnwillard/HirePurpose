# Where an emailed invitation lands.
class JoinsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :update, with: -> { redirect_to new_session_path, alert: "Try again later." }
  before_action :set_invitation

  def show
    @user = User.new
  end

  def update
    @user = @invitation.accept(**params.expect(user: %i[ name password ]).to_h.symbolize_keys.reverse_merge(name: "", password: ""))

    if @user.persisted?
      start_new_session_for @user
      redirect_to root_path, notice: "Welcome to #{@invitation.job.account.name}."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def set_invitation
      @invitation = Invitation.find_by_token_for(:acceptance, params[:token])
      redirect_to new_session_path, alert: "That invitation has expired or was already used." if @invitation.nil? || @invitation.expired?
    end
end
