class InvitationsMailer < ApplicationMailer
  def invite(invitation)
    @invitation = invitation
    @url = join_url(invitation.generate_token_for(:acceptance))
    mail to: invitation.email_address, subject: "#{invitation.invited_by.name} invited you to give feedback on #{invitation.job.title}"
  end
end
