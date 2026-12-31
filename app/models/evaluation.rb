# One reviewer's feedback on a candidate in one round. A draft until submitted.
class Evaluation < ApplicationRecord
  belongs_to :candidate
  belongs_to :round
  belongs_to :user
  has_many :scores, dependent: :destroy
  has_many :question_notes, dependent: :destroy

  enum :status, Status::ALL.to_h { |status| [ status.key, status.value ] }, validate: { allow_nil: true }

  scope :submitted, -> { where.not(submitted_at: nil) }
  scope :draft, -> { where(submitted_at: nil) }

  # Submitted feedback can't be edited.
  def readonly?
    super || submitted_at_in_database.present?
  end

  def submitted? = submitted_at.present?

  # scores: { metric_id => { value:, note: } }, answers: { question_id => note }
  def save_draft(status:, overall_note:, scores: {}, answers: {})
    candidate.job.exclusively do
      # This copy may be older than one submitted from another tab.
      raise ActiveRecord::ReadOnlyRecord, "Feedback was already submitted" if persisted? && Evaluation.submitted.exists?(id)

      update!(status: status.presence, overall_note: overall_note)

      job_metrics.each do |metric|
        next unless (given = scores[metric.id.to_s])
        self.scores.find_or_initialize_by(metric: metric).update!(value: given[:value].presence, note: given[:note])
      end
      job_metrics.flat_map(&:questions).each do |question|
        next unless answers.key?(question.id.to_s)
        question_notes.find_or_initialize_by(question: question).update!(note: answers[question.id.to_s])
      end
    end
    reload
  end

  # Returns false and lists what's missing in errors when it isn't ready.
  def submit
    candidate.job.exclusively do
      candidate.reload
      check_ready
      next false if errors.any?

      self.status ||= suggested_status.key
      update!(submitted_at: Time.current)
    end
  end

  # The candidate is still in this round, and this person still reviews it.
  def open?
    !candidate.rejected? && candidate.round_id == round_id && RoundReviewer.exists?(round_id: round_id, user_id: user_id)
  end

  # Unrounded, so ties in the ranking break on the real average.
  def weighted_average
    rated = scores.select(&:value)
    return if rated.empty?

    total_weight = rated.sum { |score| score.metric.weight }
    Rational(rated.sum { |score| score.value * score.metric.weight }, total_weight)
  end

  def suggested_status
    weighted_average && Status.suggested_for(weighted_average)
  end

  def status_value = Status[status].value

  private
    def job_metrics
      candidate.job.metrics.includes(:questions)
    end

    def check_ready
      errors.clear
      errors.add(:base, "Feedback for this round is closed") unless open?
      rated_ids = scores.select(&:value).map(&:metric_id)
      answered_ids = question_notes.select { |answer| answer.note.present? }.map(&:question_id)

      job_metrics.each do |metric|
        errors.add(:base, "Rate #{metric.name}") unless rated_ids.include?(metric.id)
        metric.questions.select(&:required).each do |question|
          errors.add(:base, "Add a note for “#{question.text}”") unless answered_ids.include?(question.id)
        end
      end
    end
end
