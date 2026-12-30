require "test_helper"

class EvaluationTest < ActiveSupport::TestCase
  setup do
    @manager, @reviewer = users(:one, :two)
    @job = create_job(manager: @manager, rounds: { "Screen" => [ @reviewer ] })
    @skills, @communication = @job.metrics
    @question = @skills.questions.create!(text: "Tell me about a project", required: true)
    @candidate = create_candidate(@job)
    @evaluation = @candidate.evaluations.new(user: @reviewer, round: @candidate.round)
  end

  test "weights the average" do
    save skills: 5, communication: 2
    assert_equal "3.8".to_r, @evaluation.weighted_average
    assert_equal :strong_contender, @evaluation.suggested_status.key
  end

  test "a draft can be incomplete but can't be submitted" do
    save skills: 4, communication: "", answer: ""
    assert_not @evaluation.submit
    assert_equal [ "Add a note for “Tell me about a project”", "Rate Communication" ], @evaluation.errors.full_messages.sort
    assert_not @evaluation.reload.submitted?
  end

  test "submitting uses the suggestion unless the reviewer picked another" do
    save skills: 5, communication: 5
    assert @evaluation.submit
    assert_equal "hire_this_person", @evaluation.reload.status

    other = create_candidate(@job, "Other").evaluations.new(user: @reviewer, round: @candidate.round)
    save evaluation: other, skills: 5, communication: 5, status: "not_a_fit"
    assert other.submit
    assert_equal "not_a_fit", other.reload.status
  end

  test "submitted feedback can't be edited" do
    save skills: 5, communication: 5
    @evaluation.submit
    evaluation = Evaluation.find(@evaluation.id)

    assert_raises(ActiveRecord::ReadOnlyRecord) { evaluation.update!(overall_note: "Changed") }
    assert_raises(ActiveRecord::ReadOnlyRecord) { evaluation.scores.first.update!(value: 1) }
    assert_raises(ActiveRecord::ReadOnlyRecord) { evaluation.question_notes.first.update!(note: "Changed") }
    assert_raises(ActiveRecord::ReadOnlyRecord) { evaluation.destroy! }
  end

  private
    def save(skills:, communication:, evaluation: @evaluation, answer: "Good answer", status: "")
      evaluation.save_draft(status: status, overall_note: "", answers: { @question.id.to_s => answer },
        scores: { @skills.id.to_s => { value: skills.to_s, note: "" }, @communication.id.to_s => { value: communication.to_s, note: "" } })
    end
end
