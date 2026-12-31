require "test_helper"

class CandidateTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    @manager, @screener, @panelist = users(:one, :two, :three)
    @job = create_job(manager: @manager, rounds: { "Screen" => [ @screener ], "Panel" => [ @panelist ] })
    @candidate = create_candidate(@job)
    @screen, @panel = @job.rounds.to_a
  end

  test "advances one round at a time, even when clicked twice" do
    assert @candidate.advance(from: @screen.id, to: @panel.id)
    assert_not Candidate.find(@candidate.id).advance(from: @screen.id, to: @panel.id)
    assert_equal @panel, @candidate.reload.round
    assert_not @candidate.advance(from: @panel.id, to: nil)
  end

  test "doesn't advance to a different round than the one shown" do
    final = @job.rounds.create!(name: "Final", position: 3)
    final.move(-1)
    assert_not Candidate.find(@candidate.id).advance(from: @screen.id, to: @panel.id)
    assert_equal @screen, @candidate.reload.round
  end

  test "rejected candidates can't advance until restored" do
    @candidate.reject!
    assert_not @candidate.advance(from: @screen.id, to: @panel.id)
    @candidate.restore!
    assert @candidate.advance(from: @screen.id, to: @panel.id)
  end

  test "waiting on includes drafts and leaves out submitted, rejected and other rounds" do
    assert_equal [ @candidate ], Candidate.waiting_on(@screener)
    assert_empty Candidate.waiting_on(@panelist)
    draft = draft_feedback(@candidate, @screener)
    assert_equal [ @candidate ], Candidate.waiting_on(@screener)
    draft.submit
    assert_empty Candidate.waiting_on(@screener)

    @candidate.advance(from: @screen.id, to: @panel.id)
    assert_equal [ @candidate ], Candidate.waiting_on(@panelist)
    @candidate.reject!
    assert_empty Candidate.waiting_on(@panelist)
  end

  test "can be deleted only before feedback is submitted" do
    draft = draft_feedback(@candidate, @screener)
    other = create_candidate(@job, "Other")
    submit_feedback(other, @screener)

    assert @candidate.destroy
    assert_not Evaluation.exists?(draft.id)
    assert_not other.destroy
  end

  test "copies contact details and files but not feedback" do
    @candidate.update!(email: "cam@example.com")
    @candidate.resume.attach(io: StringIO.new("My resume"), filename: "resume.txt", content_type: "text/plain")
    other_job = create_job(manager: @manager)
    copy = @candidate.copy_to(other_job)

    assert_equal other_job.rounds.first, copy.round
    assert_equal "cam@example.com", copy.email
    perform_enqueued_jobs { @candidate.destroy! }
    assert_equal "My resume", Candidate.find(copy.id).resume.download
  end

  test "links must be web addresses" do
    @candidate.update!(linkedin_url: "linkedin.com/in/cam", portfolio_url: "")
    assert_equal "https://linkedin.com/in/cam", @candidate.linkedin_url
    assert_nil @candidate.portfolio_url
    assert_not @candidate.update(portfolio_url: "javascript:alert(1)")
  end

  test "files must be documents" do
    @candidate.resume.attach(io: StringIO.new("<html><script>alert(1)</script></html>"), filename: "resume.html", content_type: "application/pdf")
    assert_not @candidate.valid?
  end

  test "the round must belong to the job" do
    assert_not @candidate.update(round: create_job(manager: @manager).rounds.first)
  end
end
