module JobTestHelper
  # rounds: { "Screen" => [ user, ... ], ... }. Listed users join as panelists.
  def create_job(manager:, rounds: { "Screen" => [] }, metrics: { "Skills" => 60, "Communication" => 40 })
    job = Job.build_for(manager, { title: "Designer", metrics_attributes: metrics.map { |name, weight| { name: name, weight: weight } } }, round_names: rounds.keys)
    job.save!
    rounds.values.flatten.uniq.without(manager).each { |user| job.add_member(user, role: :panelist) }
    rounds.each do |name, users|
      round(job, name).update!(reviewers: users)
    end
    job.reload
  end

  def round(job, name) = job.rounds.find_by!(name: name)

  def share(job, from, with:)
    round(job, from).update!(viewer_rounds: Array(with).map { |name| round(job, name) })
  end

  def create_candidate(job, name = "Cam Candidate", round: nil)
    job.candidates.create!(name: name, round: round ? round(job, round) : job.rounds.first)
  end

  def draft_feedback(candidate, user, rating: 3, round: nil, status: nil)
    evaluation = candidate.evaluations.new(user: user, round: round ? round(candidate.job, round) : candidate.round)
    evaluation.save_draft(status: status, overall_note: "Note from #{user.name}",
      scores: candidate.job.metrics.to_h { |metric| [ metric.id.to_s, { value: rating.to_s, note: "" } ] })
  end

  def submit_feedback(candidate, user, **options)
    draft_feedback(candidate, user, **options).tap do |evaluation|
      raise evaluation.errors.full_messages.to_sentence unless evaluation.submit
    end
  end
end
