class User < ApplicationRecord
  has_secure_password

  belongs_to :account
  has_many :sessions, dependent: :destroy
  has_many :job_members, dependent: :destroy
  has_many :jobs, through: :job_members
  has_many :managed_jobs, -> { where(job_members: { role: :manager }) }, through: :job_members, source: :job
  has_many :round_reviewers, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :password, length: { minimum: 8 }, allow_nil: true
end
