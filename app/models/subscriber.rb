class Subscriber < ApplicationRecord
  # An unconfirmed address gets at most one confirmation email per interval.
  CONFIRMATION_RESEND_INTERVAL = 24.hours
  # Global caps on confirmation emails per rolling window, so signup floods can't burn the SMTP account.
  CONFIRMATION_CAPS = { 1.hour => 10, 1.day => 30 }.freeze
  # Unconfirmed signups older than this are purged by PurgeUnconfirmedSubscribersJob.
  UNCONFIRMED_TTL = 48.hours

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  before_create { self.token = SecureRandom.urlsafe_base64(32) }

  scope :confirmed, -> { where.not(confirmed_at: nil) }
  scope :unconfirmed, -> { where(confirmed_at: nil) }
  scope :stale_unconfirmed, -> {
    cutoff = UNCONFIRMED_TTL.ago
    unconfirmed.where(created_at: ...cutoff)
      .where("confirmation_sent_at IS NULL OR confirmation_sent_at < ?", cutoff)
  }

  def self.confirmation_cap_reached?
    CONFIRMATION_CAPS.any? { |window, cap| where(confirmation_sent_at: window.ago..).count >= cap }
  end

  def confirmed? = confirmed_at.present?

  def confirmation_due?
    !confirmed? && (confirmation_sent_at.nil? || confirmation_sent_at <= CONFIRMATION_RESEND_INTERVAL.ago)
  end

  def confirm! = update!(confirmed_at: Time.current)
end
