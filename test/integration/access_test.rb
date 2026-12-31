require "test_helper"

# Every page and action, tried by people who shouldn't have it. Don't change
# these to make work pass without the owner's approval (see PLAN.md).
class AccessTest < ActionDispatch::IntegrationTest
  setup do
    @manager, @screener, @finalist, @colleague = users(:one, :two, :three, :four)
    @job = create_job(manager: @manager, rounds: { "Screen" => [ @screener ], "Final" => [ @finalist ] })
    @candidate = create_candidate(@job)
    @candidate.resume.attach(io: StringIO.new("Private resume"), filename: "resume.txt", content_type: "text/plain")
    @evaluation = submit_feedback(@candidate, @screener)
    @round = @job.rounds.first
    @member = @job.job_members.find_by!(user: @screener)
    @invitation = @job.invitations.create!(email_address: "new@example.com", role: :panelist, invited_by: @manager)
  end

  test "everything needs signing in" do
    (member_pages + candidate_pages + manager_actions).each do |verb, path|
      public_send(verb, path)
      assert_redirected_to new_session_path, "#{verb} #{path}"
    end
  end

  test "people outside the company or off the job find nothing" do
    [ users(:outsider), @colleague ].each do |user|
      sign_in_as user
      (member_pages + candidate_pages + manager_actions).each { |verb, path| assert_missing verb, path }
    end
  end

  test "panelists can't use hiring manager pages or actions" do
    sign_in_as @screener
    manager_actions.each { |verb, path| assert_missing verb, path }
  end

  test "panelists can't open candidates who haven't reached their round" do
    sign_in_as @finalist
    get job_path(@job)
    assert_response :success
    assert_no_match @candidate.name, response.body
    candidate_pages.each { |verb, path| assert_missing verb, path }
  end

  test "panelists can't open feedback that isn't shared with them" do
    @candidate.advance(from: @round.id, to: @round.next_round.id)
    sign_in_as @finalist
    get candidate_path(@candidate)
    assert_response :success
    assert_no_match "Note from #{@screener.name}", response.body
    assert_missing :get, evaluation_path(@evaluation)

    share @job, "Screen", with: "Final"
    get evaluation_path(@evaluation)
    assert_match "Note from #{@screener.name}", response.body
  end

  test "no one can open someone else's draft" do
    @candidate.advance(from: @round.id, to: @round.next_round.id)
    draft = draft_feedback(@candidate, @finalist)
    sign_in_as @manager
    assert_missing :get, evaluation_path(draft)
    get candidate_path(@candidate)
    assert_no_match "Note from #{@finalist.name}", response.body
  end

  test "hiring managers can open everything" do
    sign_in_as @manager
    (member_pages + candidate_pages + manager_pages).each do |verb, path|
      public_send(verb, path)
      assert_response :success, "#{verb} #{path}"
    end
    get candidate_file_path(@candidate, :resume)
    assert_equal "Private resume", response.body
  end

  test "files have no public links" do
    assert_not Rails.application.routes.url_helpers.respond_to?(:rails_service_blob_path)
  end

  private
    def member_pages = [ [ :get, job_path(@job) ] ]

    def candidate_pages
      [ [ :get, candidate_path(@candidate) ], [ :get, evaluation_path(@evaluation) ], [ :get, candidate_file_path(@candidate, :resume) ] ]
    end

    def manager_pages
      [ [ :get, edit_job_path(@job) ], [ :get, job_rounds_path(@job) ], [ :get, job_members_path(@job) ], [ :get, new_job_candidate_path(@job) ], [ :get, edit_candidate_path(@candidate) ] ]
    end

    def manager_actions
      manager_pages + [
        [ :patch, job_path(@job) ], [ :post, job_rounds_path(@job) ], [ :patch, job_round_path(@job, @round) ],
        [ :delete, job_round_path(@job, @round) ], [ :patch, move_job_round_path(@job, @round) ],
        [ :post, job_members_path(@job) ], [ :patch, job_member_path(@job, @member) ], [ :delete, job_member_path(@job, @member) ],
        [ :delete, job_invitation_path(@job, @invitation) ], [ :post, job_candidates_path(@job) ],
        [ :patch, candidate_path(@candidate) ], [ :delete, candidate_path(@candidate) ],
        [ :post, candidate_advancement_path(@candidate) ], [ :post, candidate_rejection_path(@candidate) ],
        [ :delete, candidate_rejection_path(@candidate) ], [ :post, candidate_copies_path(@candidate) ]
      ]
    end

    def assert_missing(verb, path)
      public_send(verb, path)
      assert_response :not_found, "#{verb} #{path}"
    end
end
