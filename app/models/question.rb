class Question < ApplicationRecord
  belongs_to :metric
  has_many :question_notes, dependent: :destroy

  validates :text, presence: true
end
