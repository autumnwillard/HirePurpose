# Decides what one person can see on one job. Every page that shows candidates
# or feedback goes through here, so private feedback can only leak in one place.
#
# - Drafts are visible only to their author.
# - Hiring managers see all submitted feedback.
# - Everyone else sees a round's feedback only if they review in a round it's
#   shared with, and the candidate has reached that round.
# - Someone who reviews in the same round has to submit their own feedback first.
class FeedbackAccess
  Face = Data.define(:user, :evaluation)

  attr_reader :job, :viewer

  def initialize(job, viewer)
    @job = job
    @viewer = viewer
    @role = job.job_members.find_by(user: viewer)&.role
    @rounds = job.rounds.includes(:round_shares, :reviewers).index_by(&:id)
    @viewer_rounds = member? ? @rounds.values.select { |round| round.reviewers.include?(viewer) } : []
  end

  def member? = @role.present?
  def manager? = @role == "manager"

  def candidates
    all = job.candidates.includes(:round, evaluations: [ :user, scores: :metric ]).to_a
    all.select { |candidate| can_see_candidate?(candidate) }
  end

  def can_see_candidate?(candidate)
    return false unless member? && candidate.job_id == job.id

    manager? || @viewer_rounds.any? { |round| reached?(candidate, round) }
  end

  def can_see?(evaluation)
    candidate = evaluation.candidate
    return false unless can_see_candidate?(candidate)
    return true if evaluation.user_id == viewer.id

    evaluation.submitted? && can_see_round?(evaluation.round_id, candidate)
  end

  # Active candidates by round, best first. Managers get empty rounds too. For
  # anyone else an empty round would be misleading, because it may only be empty
  # to them.
  def board
    active = candidates.reject(&:rejected?).group_by(&:round_id)
    @rounds.values.sort_by(&:position)
      .select { |round| manager? || active.key?(round.id) }
      .map { |round| [ round, ranked(active.fetch(round.id, [])) ] }
  end

  # Best first. Uses only feedback the viewer can see, so the order never hints
  # at private scores.
  def ranked(candidates)
    candidates.sort_by do |candidate|
      evaluations = submitted_for(candidate)
      if evaluations.any?
        [ 0, -average(evaluations.map(&:status_value)), -average(evaluations.map(&:weighted_average)), candidate.name.downcase, candidate.id ]
      else
        [ 1, 0, 0, candidate.name.downcase, candidate.id ]
      end
    end
  end

  def submitted_for(candidate)
    candidate.evaluations
      .select { |evaluation| evaluation.submitted? && can_see?(evaluation) }
      .sort_by { |evaluation| [ @rounds.fetch(evaluation.round_id).position, evaluation.user.name.downcase ] }
  end

  # One face per reviewer: submitted feedback, then whoever is still pending in
  # the current round. Other people's pending faces show only when the viewer
  # could see that round's feedback, so a missing face doesn't give anything away.
  def faces_for(candidate)
    given = submitted_for(candidate).map { |evaluation| Face.new(evaluation.user, evaluation) }
    return given if candidate.rejected?

    done = candidate.evaluations.select { |e| e.submitted? && e.round_id == candidate.round_id }.map(&:user_id)
    shows_others = can_see_round?(candidate.round_id, candidate)
    pending = @rounds.fetch(candidate.round_id).reviewers.sort_by { |user| user.name.downcase }.select do |user|
      done.exclude?(user.id) && (shows_others || user == viewer)
    end

    given + pending.map { |user| Face.new(user, nil) }
  end

  # The viewer reviews the candidate's current round and hasn't submitted.
  def can_give_feedback?(candidate)
    can_see_candidate?(candidate) && !candidate.rejected? &&
      reviews?(candidate.round_id) && !submitted_own?(candidate, candidate.round_id)
  end

  private
    def can_see_round?(round_id, candidate)
      return true if manager?
      return false if reviews?(round_id) && candidate.round_id == round_id && !submitted_own?(candidate, round_id)

      shared_with = @rounds.fetch(round_id).round_shares.map(&:viewer_round_id)
      @viewer_rounds.any? do |round|
        shared_with.include?(round.id) && reached?(candidate, round) &&
          (round.id != round_id || submitted_own?(candidate, round_id))
      end
    end

    def reviews?(round_id) = @viewer_rounds.any? { |round| round.id == round_id }

    def reached?(candidate, round)
      round.position <= @rounds.fetch(candidate.round_id).position
    end

    def submitted_own?(candidate, round_id)
      candidate.evaluations.any? { |e| e.user_id == viewer.id && e.round_id == round_id && e.submitted? }
    end

    def average(values) = values.sum.to_r / values.size
end
