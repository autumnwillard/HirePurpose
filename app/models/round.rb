class Round < ApplicationRecord
  belongs_to :job
  has_many :round_reviewers, dependent: :destroy
  has_many :reviewers, through: :round_reviewers, source: :user
  has_many :round_shares, dependent: :destroy
  has_many :viewer_rounds, through: :round_shares
  has_many :incoming_shares, class_name: "RoundShare", foreign_key: :viewer_round_id, dependent: :destroy, inverse_of: :viewer_round
  has_many :candidates
  has_many :evaluations

  normalizes :name, with: ->(name) { name.squish }
  validates :name, presence: true

  before_destroy :prevent_removing_used_round, prepend: true, unless: :destroyed_by_association

  def next_round
    job.rounds.where("position > ?", position).first
  end

  def shared? = round_shares.any?

  def removable?
    candidates.none? && evaluations.submitted.none? && job.rounds.many?
  end

  # Swaps places with the round before (-1) or after (+1).
  def move(offset)
    job.exclusively do
      ordered = job.rounds.to_a
      from = ordered.index(self)
      to = from + offset
      if to.between?(0, ordered.size - 1)
        ordered[from], ordered[to] = ordered[to], ordered[from]
        ordered.each.with_index(1) { |round, position| round.update_columns(position: position) }
      end
    end
  end

  private
    def prevent_removing_used_round
      # Leftover drafts are private, so they go quietly with the round.
      return evaluations.draft.destroy_all if removable?

      errors.add(:base, "This round has candidates or feedback, or is the only one")
      throw :abort
    end
end
