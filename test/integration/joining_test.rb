require "test_helper"

class JoiningTest < ActionDispatch::IntegrationTest
  setup do
    @manager = users(:one)
    @job = create_job(manager: @manager, rounds: { "Screen" => [], "Final" => [] })
  end

  test "signing up starts a new company" do
    post registration_path, params: { user: { name: "Nia New", company: "Newco", email_address: "nia@example.com", password: "long enough" } }
    assert_redirected_to root_path
    assert_equal "Newco", User.find_by!(email_address: "nia@example.com").account.name

    assert_no_difference [ "Account.count", "User.count" ] do
      post registration_path, params: { user: { name: "Nia", company: "", email_address: "bad", password: "short" } }
    end
    assert_response :unprocessable_entity
  end

  test "colleagues are added right away" do
    sign_in_as @manager
    assert_enqueued_emails 0 do
      invite "TWO@example.com", rounds: [ "Final" ]
    end
    assert_equal [ users(:two) ], round(@job, "Final").reviewers
  end

  test "someone new joins the company and job by email, once" do
    sign_in_as @manager
    assert_enqueued_emails(1) { invite "nia@example.com", rounds: [ "Final" ] }
    path = join_path(Invitation.sole.generate_token_for(:acceptance))
    sign_out

    get path
    assert_response :success
    patch path, params: { user: { name: "Nia New", password: "short" } }
    assert_response :unprocessable_entity
    patch path, params: { user: { name: "Nia New", password: "long enough" } }
    assert_redirected_to root_path

    nia = User.find_by!(email_address: "nia@example.com")
    assert_equal @manager.account, nia.account
    assert nia.job_members.sole.panelist?
    assert_equal [ nia ], round(@job, "Final").reviewers

    get path
    assert_redirected_to new_session_path
  end

  test "canceled and expired invitations don't work" do
    invitation = @job.invitations.create!(email_address: "nia@example.com", role: :panelist, invited_by: @manager)
    path = join_path(invitation.generate_token_for(:acceptance))
    travel(15.days) { get path }
    assert_redirected_to new_session_path

    invitation.destroy!
    get path
    assert_redirected_to new_session_path
  end

  test "joining doesn't use up other invitations that have expired" do
    old_job = create_job(manager: @manager)
    old_job.invitations.create!(email_address: "nia@example.com", role: :manager, invited_by: @manager, created_at: 60.days.ago)
    invitation = @job.invitations.create!(email_address: "nia@example.com", role: :panelist, invited_by: @manager)
    patch join_path(invitation.generate_token_for(:acceptance)), params: { user: { name: "Nia New", password: "long enough" } }

    assert_equal [ @job ], User.find_by!(email_address: "nia@example.com").jobs
  end

  test "inviting someone again replaces the old link" do
    sign_in_as @manager
    invite "nia@example.com"
    old_path = join_path(Invitation.sole.generate_token_for(:acceptance))
    invite "nia@example.com"
    assert_equal 1, Invitation.count
    get old_path
    assert_redirected_to new_session_path
  end

  test "someone in another company can't be pulled in" do
    sign_in_as @manager
    invite users(:outsider).email_address
    path = join_path(Invitation.sole.generate_token_for(:acceptance))
    patch path, params: { user: { name: "Ola", password: "long enough" } }
    assert_response :unprocessable_entity
    assert_equal accounts(:other), users(:outsider).reload.account
  end

  private
    def invite(email, rounds: [])
      post job_members_path(@job), params: { invitation: { email_address: email, role: "panelist", round_ids: rounds.map { |name| round(@job, name).id } } }
    end
end
