require "test_helper"

# Who can see which feedback, from SPEC.md. Don't change these to make work
# pass without the owner's approval (see PLAN.md).
class FeedbackAccessTest < ActiveSupport::TestCase
  setup do
    @manager, @screener, @panelist, @finalist = users(:one, :two, :three, :four)
    @job = create_job(manager: @manager, rounds: { "Screen" => [ @screener ], "Panel" => [ @panelist ], "Final" => [ @finalist ] })
    @candidate = create_candidate(@job)
  end

  # Private rounds

  test "rounds are private by default, even from others in the round" do
    round(@job, "Screen").reviewers << @panelist
    evaluation = submit_feedback(@candidate, @screener)
    submit_feedback(@candidate, @panelist)
    move_to "Final"

    assert_hidden evaluation, from: @panelist
    assert_hidden evaluation, from: @finalist
  end

  test "hiring managers see all submitted feedback without giving their own" do
    round(@job, "Screen").reviewers << @manager
    assert_visible submit_feedback(@candidate, @screener), to: @manager
  end

  test "reviewers always see their own feedback" do
    evaluation = submit_feedback(@candidate, @screener)
    assert_visible evaluation, to: @screener
    move_to "Final"
    assert_visible evaluation, to: @screener
  end

  test "drafts are private, even from hiring managers and rounds they're shared with" do
    share @job, "Screen", with: %w[ Screen Final ]
    evaluation = draft_feedback(@candidate, @screener)
    move_to "Final"

    assert_visible evaluation, to: @screener
    assert_hidden evaluation, from: @manager
    assert_hidden evaluation, from: @finalist
  end

  # Shared rounds

  test "sharing covers only the chosen rounds" do
    share @job, "Screen", with: "Final"
    evaluation = submit_feedback(@candidate, @screener)
    move_to "Final"

    assert_visible evaluation, to: @finalist
    assert_hidden evaluation, from: @panelist
  end

  test "sharing with another round doesn't include the round itself" do
    share @job, "Screen", with: "Final"
    round(@job, "Screen").reviewers << @panelist
    evaluation = submit_feedback(@candidate, @screener)
    submit_feedback(@candidate, @panelist)

    assert_hidden evaluation, from: @panelist
  end

  test "sharing isn't mutual" do
    share @job, "Screen", with: "Final"
    move_to "Final"
    assert_hidden submit_feedback(@candidate, @finalist), from: @screener
  end

  test "a later round can be shared back with an earlier one" do
    share @job, "Panel", with: "Screen"
    move_to "Panel"
    assert_visible submit_feedback(@candidate, @panelist), to: @screener
  end

  test "reviewers in the same round see each other only after submitting" do
    share @job, "Screen", with: "Screen"
    round(@job, "Screen").reviewers << @panelist
    evaluation = submit_feedback(@candidate, @screener)

    assert_hidden evaluation, from: @panelist
    draft = draft_feedback(@candidate, @panelist)
    assert_hidden evaluation, from: @panelist
    draft.submit
    assert_visible evaluation, to: @panelist
  end

  test "submitting for one candidate doesn't open another" do
    share @job, "Screen", with: "Screen"
    round(@job, "Screen").reviewers << @panelist
    other = create_candidate(@job, "Olive Other")
    evaluation = submit_feedback(other, @screener)
    submit_feedback(@candidate, @panelist)

    assert_hidden evaluation, from: @panelist
  end

  test "someone who also reviews a later round can't use it to peek before submitting" do
    share @job, "Screen", with: %w[ Screen Final ]
    round(@job, "Screen").reviewers << @finalist
    evaluation = submit_feedback(@candidate, @screener)

    assert_hidden evaluation, from: @finalist
    move_to "Final"
    assert_visible evaluation, to: @finalist
  end

  test "someone who also reviews an earlier round can't use it to peek before submitting" do
    share @job, "Panel", with: %w[ Screen Panel ]
    round(@job, "Panel").reviewers << @screener
    move_to "Panel"
    evaluation = submit_feedback(@candidate, @panelist)

    assert_hidden evaluation, from: @screener
    submit_feedback(@candidate, @screener)
    assert_visible evaluation, to: @screener
  end

  # Candidates

  test "reviewers see a candidate once it reaches their round" do
    assert_equal [ @candidate ], access(@screener).candidates
    assert_empty access(@finalist).candidates
    move_to "Final"
    assert_equal [ @candidate ], access(@finalist).candidates
    assert_equal [ @candidate ], access(@screener).candidates
  end

  test "panelists with no round see no candidates" do
    round(@job, "Screen").update!(reviewers: [])
    assert_empty access(@screener).candidates
  end

  test "people outside the job see nothing" do
    evaluation = submit_feedback(@candidate, @screener)
    assert_empty access(users(:outsider)).candidates
    assert_hidden evaluation, from: users(:outsider)

    @job.job_members.find_by!(user: @screener).destroy!
    assert_hidden evaluation, from: @screener
  end

  test "access to one job says nothing about another" do
    other_job = create_job(manager: @screener)
    assert_not access(@manager).can_see_candidate?(create_candidate(other_job))
  end

  # Ranking and faces

  test "ranks by average status, then weighted average, with no feedback last" do
    tied_low = create_candidate(@job, "Tied Low")
    tied_high = create_candidate(@job, "Tied High")
    draft_only = create_candidate(@job, "Draft Only")
    best = create_candidate(@job, "Zed Best")
    submit_feedback(tied_low, @screener, rating: 3, status: :strong_contender)
    submit_feedback(tied_high, @screener, rating: 4, status: :strong_contender)
    submit_feedback(best, @screener, rating: 5)
    draft_feedback(draft_only, @screener, rating: 5)

    access = access(@manager)
    assert_equal [ "Zed Best", "Tied High", "Tied Low", "Cam Candidate", "Draft Only" ], access.ranked(access.candidates).map(&:name)
  end

  test "the order never reflects feedback the viewer can't see" do
    round(@job, "Screen").reviewers << @panelist
    favorite = create_candidate(@job, "Zed Favorite")
    submit_feedback(favorite, @screener, rating: 5)
    submit_feedback(@candidate, @screener, rating: 1)

    assert_equal [ "Zed Favorite", "Cam Candidate" ], names_for(@manager)
    assert_equal [ "Cam Candidate", "Zed Favorite" ], names_for(@panelist)
  end

  test "faces show earlier rounds, then who is pending now" do
    submit_feedback(@candidate, @screener)
    move_to "Panel"
    assert_equal [ [ @screener, true ], [ @panelist, false ] ], faces(@manager)
  end

  test "faces don't reveal who has submitted when the viewer can't see the round" do
    round(@job, "Screen").reviewers << @panelist
    assert_equal [ [ @panelist, false ] ], faces(@panelist)
    submit_feedback(@candidate, @screener)
    assert_equal [ [ @panelist, false ] ], faces(@panelist)
  end

  private
    def move_to(name)
      @candidate.update!(round: round(@job, name))
    end

    def access(user) = FeedbackAccess.new(Job.find(@job.id), user)

    def names_for(user)
      access = access(user)
      access.ranked(access.candidates).map(&:name)
    end

    def faces(user)
      access(user).faces_for(Candidate.find(@candidate.id)).map { |face| [ face.user, face.evaluation.present? ] }
    end

    def assert_visible(evaluation, to:)
      assert access(to).can_see?(Evaluation.find(evaluation.id)), "expected #{to.name} to see it"
    end

    def assert_hidden(evaluation, from:)
      assert_not access(from).can_see?(Evaluation.find(evaluation.id)), "expected it hidden from #{from.name}"
    end
end
