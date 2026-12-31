class Metric < ApplicationRecord
  belongs_to :job
  has_many :questions, -> { order(:id) }, dependent: :destroy
  has_many :scores, dependent: :destroy

  accepts_nested_attributes_for :questions, allow_destroy: true, reject_if: ->(question) { question[:id].blank? && question[:text].blank? }

  normalizes :name, with: ->(name) { name.squish }
  validates :name, presence: true
  validates :weight, numericality: { only_integer: true, in: 1..100 }

  # Whole percents that total 100, with the leftover going to the first ones.
  def self.even_weights(count)
    share, leftover = 100.divmod(count)
    Array.new(count) { |index| index < leftover ? share + 1 : share }
  end

  def altered?
    changed_for_autosave?
  end
end
