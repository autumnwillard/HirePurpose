class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_registration_path, alert: "Try again later." }

  def new
    @user = User.new(account: Account.new)
  end

  # Signing up starts a new company. Joining an existing one takes an invitation.
  def create
    @user = User.new(user_params)
    @user.build_account(name: params.dig(:user, :company))

    if @user.account.valid? & @user.valid?
      @user.save!
      start_new_session_for @user
      redirect_to root_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def user_params
      params.expect(user: %i[ name email_address password ])
    end
end
