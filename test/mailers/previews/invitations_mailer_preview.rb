# See at http://localhost:3000/rails/mailers/invitations_mailer
class InvitationsMailerPreview < ActionMailer::Preview
  def invite
    InvitationsMailer.invite(Invitation.take || Job.take.invitations.new(id: 0, email_address: "new@example.com", role: :panelist, invited_by: User.take))
  end
end
