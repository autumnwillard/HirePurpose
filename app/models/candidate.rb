class Candidate < ApplicationRecord
  FILE_TYPES = {
    "application/pdf" => "PDF",
    "application/msword" => "Word",
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document" => "Word",
    "application/rtf" => "RTF",
    "text/rtf" => "RTF",
    "text/plain" => "text"
  }.freeze
  MAX_FILE_SIZE = 10.megabytes

  belongs_to :job
  belongs_to :round
  has_many :evaluations, dependent: :destroy
  has_one_attached :resume
  has_one_attached :cover_letter

  scope :active, -> { where(rejected_at: nil) }
  scope :rejected, -> { where.not(rejected_at: nil) }

  # In a round the user reviews, and the user hasn't submitted feedback there yet.
  scope :waiting_on, ->(user) {
    active
      .joins(round: :round_reviewers).where(round_reviewers: { user_id: user.id })
      .where.not(Evaluation.submitted.where(user: user)
        .where("evaluations.candidate_id = candidates.id AND evaluations.round_id = candidates.round_id").arel.exists)
  }

  normalizes :name, with: ->(name) { name.squish }
  normalizes :email, :phone, with: ->(value) { value.strip.presence }
  normalizes :linkedin_url, :portfolio_url, with: ->(url) {
    url = url.strip
    url.blank? || url.match?(/\A[a-z][a-z0-9+.-]*:/i) ? url.presence : "https://#{url}"
  }

  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validates :linkedin_url, :portfolio_url, format: { with: /\Ahttps?:\/\/[^\s]+\z/i, message: "must be a web address" }, allow_nil: true
  validate :round_belongs_to_job
  validate :files_are_documents

  before_destroy :prevent_deleting_with_feedback, prepend: true, unless: :destroyed_by_association

  def rejected? = rejected_at.present?
  def reject! = job.exclusively { update!(rejected_at: Time.current) }
  def restore! = job.exclusively { update!(rejected_at: nil) }

  # Takes the rounds shown on the button, so clicking twice, or a reorder in the
  # meantime, can't send someone to an unexpected round.
  def advance(from:, to:)
    job.exclusively do
      reload
      next_round = round.next_round
      next false if rejected? || next_round.nil? || round_id != from.to_i || next_round.id != to.to_i

      update!(round: next_round)
    end
  end

  def deletable? = evaluations.submitted.none?

  # Feedback stays with the original job.
  def copy_to(other_job)
    other_job.candidates.new(slice(:name, :email, :phone, :linkedin_url, :portfolio_url)) do |copy|
      copy.round = other_job.rounds.first
      copy.resume.attach(resume.blob) if resume.attached?
      copy.cover_letter.attach(cover_letter.blob) if cover_letter.attached?
      copy.save!
    end
  end

  private
    def round_belongs_to_job
      errors.add(:round, "must be in the same job") if round && round.job_id != job_id
    end

    def files_are_documents
      { resume: resume, cover_letter: cover_letter }.each do |name, file|
        next unless file.attached?

        errors.add(name, "must be a PDF, Word, RTF or text file") unless FILE_TYPES.key?(file.content_type)
        errors.add(name, "must be smaller than 10 MB") if file.byte_size > MAX_FILE_SIZE
      end
    end

    def prevent_deleting_with_feedback
      return if deletable?

      errors.add(:base, "Candidates with feedback can't be deleted. Reject them instead.")
      throw :abort
    end
end
