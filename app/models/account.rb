class Account < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :jobs, dependent: :destroy

  normalizes :name, with: ->(name) { name.squish }
  validates :name, presence: true
end
