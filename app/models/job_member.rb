class JobMember < ApplicationRecord
  belongs_to :job
  belongs_to :user

  enum :role, { manager: "manager", panelist: "panelist" }, validate: true

  validates :user_id, uniqueness: { scope: :job_id }
  validate :same_account
  validate :job_keeps_a_manager, on: :update

  before_destroy :prevent_removing_last_manager, unless: :destroyed_by_association
  after_destroy :leave_rounds, unless: :destroyed_by_association

  def last_manager?
    role_in_database == "manager" && job.job_members.manager.where.not(id: id).none?
  end

  private
    def same_account
      errors.add(:user, "must be in the same company") if user && job && user.account_id != job.account_id
    end

    def job_keeps_a_manager
      errors.add(:base, "A job needs at least one hiring manager") if panelist? && last_manager?
    end

    def prevent_removing_last_manager
      return unless last_manager?

      errors.add(:base, "A job needs at least one hiring manager")
      throw :abort
    end

    # Submitted feedback stays with the job. Drafts were private, so they go.
    def leave_rounds
      RoundReviewer.where(user: user, round: job.rounds).destroy_all
      job.evaluations.draft.where(user: user).destroy_all
    end
end
