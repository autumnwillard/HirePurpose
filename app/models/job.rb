class Job < ApplicationRecord
  belongs_to :account
  has_many :job_members, dependent: :destroy
  has_many :users, through: :job_members
  has_many :rounds, -> { order(:position) }, dependent: :destroy
  has_many :metrics, -> { order(:id) }, dependent: :destroy
  has_many :candidates, dependent: :destroy
  has_many :evaluations, through: :candidates
  has_many :invitations, dependent: :destroy

  accepts_nested_attributes_for :metrics, allow_destroy: true

  normalizes :title, with: ->(title) { title.squish }

  validates :title, presence: true
  validate :metrics_total_100
  validate :metric_names_are_unique
  validate :metrics_stay_locked

  # The creator manages the job and reviews in every round it starts with.
  def self.build_for(creator, attributes, round_names: [])
    round_names = round_names.map(&:squish).compact_blank.presence || [ "Screen" ]

    creator.account.jobs.new(attributes) do |job|
      job.job_members.build(user: creator, role: :manager)
      round_names.each.with_index(1) do |name, position|
        job.rounds.build(name: name, position: position).round_reviewers.build(user: creator)
      end
    end
  end

  # Runs one change to this job at a time, on fresh data. Anything that submits
  # feedback, or changes who can give it or what it's worth, goes through here.
  def exclusively
    with_lock do
      self.class.connection_pool.with_connection(&:clear_query_cache)
      yield
    end
  end

  def managed_by?(user)
    job_members.manager.exists?(user: user)
  end

  # Changing metrics after someone has submitted would change their scores.
  def metrics_locked?
    persisted? && evaluations.submitted.exists?
  end

  def add_member(user, role:, round_ids: [])
    transaction do
      job_members.create!(user: user, role: role)
      rounds.where(id: round_ids).each { |round| round.round_reviewers.find_or_create_by!(user: user) }
    end
  end

  private
    def kept_metrics
      metrics.reject(&:marked_for_destruction?)
    end

    def metrics_total_100
      if kept_metrics.empty?
        errors.add(:base, "Add at least one metric")
      elsif kept_metrics.sum { |metric| metric.weight.to_i } != 100
        errors.add(:base, "Metric weights must total 100%")
      end
    end

    def metric_names_are_unique
      names = kept_metrics.map { |metric| metric.name.to_s.downcase }.compact_blank
      errors.add(:base, "Metric names must be different") if names.uniq.size != names.size
    end

    def metrics_stay_locked
      return unless metrics.any?(&:altered?) && metrics_locked?

      errors.add(:base, "Metrics and questions are locked because feedback has been submitted")
    end
end
