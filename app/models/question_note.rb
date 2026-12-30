class QuestionNote < ApplicationRecord
  belongs_to :evaluation
  belongs_to :question

  def readonly? = super || evaluation&.readonly?
end
