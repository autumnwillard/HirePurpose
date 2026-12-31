require "test_helper"

class FeedbacksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @manager, @reviewer = users(:one, :two)
    @job = create_job(manager: @manager, rounds: { "Screen" => [ @reviewer ], "Final" => [ @reviewer ] })
    @candidate = create_candidate(@job)
    sign_in_as @reviewer
  end

  test "saves a draft, then submits it once" do
    send_feedback rating: ""
    assert_redirected_to root_path
    assert_not evaluation.submitted?

    send_feedback rating: "", submit: "1"
    assert_response :unprocessable_entity
    assert_select "[role=alert] li", "Rate Skills"

    send_feedback rating: "4", submit: "1"
    assert_redirected_to @candidate
    assert_equal "strong_contender", evaluation.status

    send_feedback rating: "1", submit: "1"
    assert_equal [ 4, 4 ], evaluation.scores.map(&:value)
  end

  test "feedback for a round the candidate has left isn't saved in the new one" do
    old_round = @candidate.round_id
    advance
    send_feedback rating: "4", submit: "1", round_id: old_round
    assert_empty @candidate.evaluations
  end

  test "only reviewers of the current round can give feedback" do
    sign_in_as @manager
    send_feedback rating: "4", submit: "1"
    assert_empty @candidate.evaluations
  end

  test "rejected candidates don't take feedback" do
    @candidate.reject!
    send_feedback rating: "4", submit: "1"
    assert_empty @candidate.evaluations
  end

  test "nothing can change submitted feedback, even a save already under way" do
    before_lock { submit_feedback(Candidate.find(@candidate.id), @reviewer, rating: 5) }
    send_feedback rating: "1", submit: "1"
    assert_redirected_to @candidate
    assert_equal [ 5, 5 ], evaluation.scores.map(&:value)
  end

  test "feedback isn't saved when the candidate moves on or the reviewer changes mid-save" do
    [ -> { advance }, -> { Candidate.find(@candidate.id).reject! }, -> { @candidate.round.round_reviewers.destroy_all } ].each do |change|
      @candidate = create_candidate(@job)
      before_lock(&change)
      send_feedback rating: "4", submit: "1"
      assert_response :redirect
      assert_empty @candidate.evaluations.reload
    end
  end

  test "malformed feedback is refused or ignored" do
    patch candidate_feedback_path(@candidate), params: { round_id: @candidate.round_id, feedback: "x" }
    assert_response :bad_request

    patch candidate_feedback_path(@candidate), params: { round_id: @candidate.round_id, feedback: { scores: { @job.metrics.first.id => "x" } } }
    assert_empty evaluation.scores
  end

  private
    def advance
      candidate = Candidate.find(@candidate.id)
      candidate.advance(from: candidate.round_id, to: candidate.round.next_round.id)
    end

    # Runs the block after a request's first checks, just before it gets the lock.
    def before_lock(&block)
      original = Job.instance_method(:exclusively)
      Job.define_method(:exclusively) do |&work|
        Job.define_method(:exclusively, original)
        block.call
        exclusively(&work)
      end
    end

    def evaluation = @candidate.evaluations.sole

    def send_feedback(rating:, submit: nil, round_id: @candidate.round_id)
      scores = @job.metrics.to_h { |metric| [ metric.id, { value: rating, note: "" } ] }
      patch candidate_feedback_path(@candidate), params: { round_id: round_id, submit: submit, feedback: { status: "", overall_note: "", scores: scores } }.compact
    end
end
