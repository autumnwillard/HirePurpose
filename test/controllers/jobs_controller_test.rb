require "test_helper"

class JobsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @manager = users(:one)
    sign_in_as @manager
  end

  test "creates a job with metrics, questions and rounds" do
    post jobs_path, params: { round_names: [ "Screen", "", "Final" ], job: { title: "Designer", metrics_attributes: {
      "0" => { name: "Skills", weight: "70", questions_attributes: { "0" => { text: "Why design?", required: "1" }, "1" => { text: "" } } },
      "1" => { name: "Communication", weight: "30" }
    } } }
    job = Job.last
    assert_redirected_to job_members_path(job)
    assert_equal [ 70, 30 ], job.metrics.map(&:weight)
    assert_equal [ "Why design?" ], job.metrics.first.questions.map(&:text)
    assert_equal %w[ Screen Final ], job.rounds.map(&:name)
  end

  test "explains weights that don't add up" do
    post jobs_path, params: { job: { title: "Designer", metrics_attributes: { "0" => { name: "Skills", weight: "70" } } } }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", /must total 100%/
  end

  test "round settings ignore people and rounds from outside the job" do
    job = create_job(manager: @manager)
    foreign_round = create_job(manager: @manager).rounds.first
    patch job_round_path(job, job.rounds.first), params: { round: { name: "Screen", sharing: "shared", user_ids: [ @manager.id, users(:outsider).id, users(:two).id ], viewer_round_ids: [ job.rounds.first.id, foreign_round.id ] } }

    round = job.rounds.first
    assert_equal [ @manager ], round.reviewers
    assert_equal [ round ], round.viewer_rounds
  end

  test "copies candidates only to jobs the person manages" do
    job = create_job(manager: @manager)
    candidate = create_candidate(job)
    post candidate_copies_path(candidate), params: { other_job_id: create_job(manager: users(:two)).id }
    assert_response :not_found

    other = create_job(manager: @manager)
    post candidate_copies_path(candidate), params: { other_job_id: other.id }
    assert_equal [ candidate.name ], other.candidates.map(&:name)
  end

  test "deleting a candidate takes typing delete" do
    candidate = create_candidate(create_job(manager: @manager))
    delete candidate_path(candidate), params: { confirmation: "yes" }
    assert Candidate.exists?(candidate.id)
    delete candidate_path(candidate), params: { confirmation: "delete" }
    assert_not Candidate.exists?(candidate.id)
  end

  test "the board shows empty rounds and names of early candidates only to managers" do
    reviewer = users(:two)
    job = create_job(manager: @manager, rounds: { "Screen" => [], "Final" => [ reviewer ] })
    create_candidate(job, "Early Bird")

    get job_path(job)
    assert_equal %w[ Screen Final ], css_select(".lane__name").map { |h2| h2.text.split.first }

    sign_in_as reviewer
    get job_path(job)
    assert_select ".lane", 0
    assert_select "main", text: /Early Bird/, count: 0
  end

  test "moving and restoring from the board come back to it" do
    job = create_job(manager: @manager, rounds: { "Screen" => [], "Final" => [] })
    candidate = create_candidate(job)

    post candidate_advancement_path(candidate), params: { round_id: round(job, "Screen").id, next_round_id: round(job, "Final").id, from: "job" }
    assert_redirected_to job
    follow_redirect!
    assert_select ".tile--moved a", candidate.name

    candidate.reload.reject!
    delete candidate_rejection_path(candidate), params: { from: "job" }
    assert_redirected_to job
    assert_not candidate.reload.rejected?

    candidate.reject!
    delete candidate_rejection_path(candidate), params: { from: "rejected" }
    assert_redirected_to job_path(job, show: "rejected")
  end

  test "panelists see rejected candidates from their rounds, without a way to restore them" do
    reviewer = users(:two)
    job = create_job(manager: @manager, rounds: { "Screen" => [], "Final" => [ reviewer ] })
    create_candidate(job, "Early Bird").reject!
    create_candidate(job, "Late Bird", round: "Final").reject!

    sign_in_as reviewer
    get job_path(job)
    assert_equal [ "Late Bird" ], css_select(".rejected li").map { |li| li.text.squish }
    assert_select "button", text: "Restore", count: 0
  end
end
