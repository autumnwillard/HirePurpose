class Score < ApplicationRecord
  belongs_to :evaluation
  belongs_to :metric

  validates :value, numericality: { only_integer: true, in: 1..5 }, allow_nil: true

  def readonly? = super || evaluation&.readonly?
end
