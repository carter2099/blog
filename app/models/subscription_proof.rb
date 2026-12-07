# Signed, timestamped token that the subscribe form's JavaScript fetches and submits.
# Signup bots post the scraped form without running JavaScript, so they never hold one;
# a token used too soon after issue is a scripted submit, too late a stale page.
class SubscriptionProof
  MIN_AGE = 2.seconds
  MAX_AGE = 2.hours

  def self.issue
    verifier.generate(Time.current.to_f, purpose: :subscribe, expires_in: MAX_AGE)
  end

  def self.valid?(token)
    return false unless token.is_a?(String) && token.present?

    issued_at = verifier.verified(token, purpose: :subscribe)
    issued_at.is_a?(Numeric) && (Time.current.to_f - issued_at).between?(MIN_AGE.to_f, MAX_AGE.to_f)
  end

  def self.verifier = Rails.application.message_verifier(:subscription_proof)
end
