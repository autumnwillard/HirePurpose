class Invitation < ApplicationRecord
  belongs_to :job
  belongs_to :invited_by, class_name: "User"

  enum :role, { manager: "manager", panelist: "panelist" }, validate: true

  LIFETIME = 14.days

  scope :pending, -> { where(accepted_at: nil) }
  scope :usable, -> { pending.where(created_at: LIFETIME.ago..) }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  validates :email_address, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true },
    uniqueness: { scope: :job_id, message: "has already been invited" }

  # Stops working once accepted. Check expired? too: the limit counts from the
  # invitation, not from when its link was last copied.
  generates_token_for(:acceptance) { accepted_at }

  def expired? = created_at < LIFETIME.ago

  # Creates the person's login and joins them to every job in this company that
  # has invited them. Returns the user, unsaved with errors if something's wrong.
  def accept(name:, password:)
    user = job.account.users.new(name: name, password: password, email_address: email_address)

    transaction do
      if user.save
        Invitation.usable.where(email_address: email_address, job: job.account.jobs).each do |invitation|
          invitation.job.add_member(user, role: invitation.role, round_ids: invitation.round_ids)
          invitation.update!(accepted_at: Time.current)
        end
      end
    end

    user
  end
end
