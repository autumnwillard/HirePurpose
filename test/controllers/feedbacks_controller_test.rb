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
    @candidate.advance_from(old_round)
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

  private
    def evaluation = @candidate.evaluations.sole

    def send_feedback(rating:, submit: nil, round_id: @candidate.round_id)
      scores = @job.metrics.to_h { |metric| [ metric.id, { value: rating, note: "" } ] }
      patch candidate_feedback_path(@candidate), params: { round_id: round_id, submit: submit, feedback: { status: "", overall_note: "", scores: scores } }.compact
    end
end
