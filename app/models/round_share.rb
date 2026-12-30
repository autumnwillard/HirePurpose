# Lets reviewers in viewer_round see the feedback given in round.
class RoundShare < ApplicationRecord
  belongs_to :round
  belongs_to :viewer_round, class_name: "Round"

  validate :same_job

  private
    def same_job
      errors.add(:viewer_round, "must be in the same job") if round && viewer_round && round.job_id != viewer_round.job_id
    end
end
