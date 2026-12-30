require "test_helper"

class JobTest < ActiveSupport::TestCase
  setup { @manager, @panelist = users(:one, :two) }

  test "starts with the creator managing it and reviewing its first round" do
    job = create_job(manager: @manager, rounds: { "Screen" => [ @manager ] })
    assert job.managed_by?(@manager)
    assert_equal [ @manager ], job.rounds.first.reviewers
  end

  test "gets a first round when none are named" do
    job = Job.build_for(@manager, { title: "Designer" }, round_names: [ "", " " ])
    assert_equal [ "Screen" ], job.rounds.map(&:name)
  end

  test "weights are even whole percents with the leftover going first" do
    assert_equal [ 34, 33, 33 ], Metric.even_weights(3)
    assert_equal [ 15, 15, 14, 14, 14, 14, 14 ], Metric.even_weights(7)
  end

  test "weights must total 100" do
    assert_raises(ActiveRecord::RecordInvalid) { create_job(manager: @manager, metrics: { "Skills" => 60, "Communication" => 30 }) }
    assert_raises(ActiveRecord::RecordInvalid) { create_job(manager: @manager, metrics: {}) }
  end

  test "metrics and questions lock once feedback is submitted" do
    job = create_job(manager: @manager, rounds: { "Screen" => [ @panelist ] })
    skills, communication = job.metrics
    candidate = create_candidate(job)
    draft = draft_feedback(candidate, @panelist)
    assert Job.find(job.id).update(metrics_attributes: [ { id: skills.id, weight: 50 }, { id: communication.id, weight: 50 } ])

    assert draft.reload.submit
    [
      { metrics_attributes: [ { id: skills.id, weight: 40 }, { id: communication.id, weight: 60 } ] },
      { metrics_attributes: [ { id: skills.id, name: "Craft" } ] },
      { metrics_attributes: [ { id: skills.id, questions_attributes: [ { text: "Why?" } ] } ] },
      { metrics_attributes: [ { id: skills.id, _destroy: "1" }, { id: communication.id, weight: 100 } ] }
    ].each { |change| assert_not Job.find(job.id).update(change), change.inspect }
    assert Job.find(job.id).update(title: "Senior Designer")
  end

  test "a job always has a manager" do
    job = create_job(manager: @manager, rounds: { "Screen" => [ @panelist ] })
    member = job.job_members.manager.sole
    assert_not member.destroy
    assert_not member.update(role: :panelist)

    job.job_members.panelist.sole.update!(role: :manager)
    assert member.reload.destroy
  end

  test "removing someone keeps submitted feedback and drops drafts" do
    job = create_job(manager: @manager, rounds: { "Screen" => [ @panelist ] })
    submitted = submit_feedback(create_candidate(job, "A"), @panelist)
    draft = draft_feedback(create_candidate(job, "B"), @panelist)
    job.job_members.find_by!(user: @panelist).destroy!

    assert Evaluation.exists?(submitted.id)
    assert_not Evaluation.exists?(draft.id)
    assert_empty job.rounds.first.reviewers.reload
  end

  test "members must be in the same company" do
    job = create_job(manager: @manager)
    assert_raises(ActiveRecord::RecordInvalid) { job.add_member(users(:outsider), role: :panelist) }
  end

  test "rounds can be reordered, and removed only when unused" do
    job = create_job(manager: @manager, rounds: { "Screen" => [], "Panel" => [], "Final" => [] })
    round(job, "Final").move(-1)
    assert_equal %w[ Screen Final Panel ], job.rounds.reload.map(&:name)
    round(job, "Screen").move(-1)
    assert_equal %w[ Screen Final Panel ], job.rounds.reload.map(&:name)

    candidate = create_candidate(job)
    assert_not round(job, "Screen").destroy
    draft_feedback(candidate, @manager, round: "Panel")
    assert round(job, "Panel").destroy
  end
end
