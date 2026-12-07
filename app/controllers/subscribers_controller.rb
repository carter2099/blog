require "ipaddr"

class SubscribersController < ApplicationController
  # Same answer whether the address is new, pending, throttled, capped, or already subscribed,
  # so the form can't be used to enumerate subscribers.
  NEUTRAL_NOTICE = "Thanks! If that address can be subscribed, a confirmation email is on its way."

  # Resolves Rails.cache per request; rate_limit's default store is captured at class load.
  module RateLimitStore
    def self.increment(...) = Rails.cache.increment(...)
  end

  allow_unauthenticated_access
  # RFC 8058 one-click unsubscribe is POSTed by mail providers without a session or CSRF token.
  skip_forgery_protection only: :one_click_unsubscribe

  rate_limit to: 5, within: 1.hour, only: :create, store: RateLimitStore,
    by: -> { self.class.rate_limit_key(request.remote_ip) },
    with: -> { render plain: "Too many requests. Please try again later.", status: :too_many_requests }

  # Per IPv4 address, or per IPv6 /64 (one host usually owns the whole /64).
  def self.rate_limit_key(ip)
    addr = IPAddr.new(ip).native
    addr.ipv6? ? "#{addr.mask(64)}/64" : addr.to_s
  rescue IPAddr::Error
    ip.to_s
  end

  def new
  end

  def proof
    response.headers["Cache-Control"] = "no-store"
    render json: { token: SubscriptionProof.issue }
  end

  def create
    # Honeypot: humans never see this field; bots that fill it get the normal notice.
    return redirect_to(new_subscriber_path, notice: NEUTRAL_NOTICE) if params[:website].present?

    unless SubscriptionProof.valid?(params[:proof])
      flash.now.alert = "We couldn't verify this request. Please make sure JavaScript is enabled, wait a moment, and try again."
      return render(:new, status: :unprocessable_entity)
    end

    subscriber = Subscriber.find_or_initialize_by(email: params[:email].to_s.strip.downcase)
    if subscriber.new_record? && subscriber.invalid?
      flash.now.alert = subscriber.errors.full_messages.join(", ")
      return render(:new, status: :unprocessable_entity)
    end

    send_confirmation(subscriber) if subscriber.confirmation_due?
    redirect_to new_subscriber_path, notice: NEUTRAL_NOTICE
  end

  # GET only shows a button: mail scanners that prefetch links must not confirm the address.
  def confirm
    @subscriber = Subscriber.find_by(token: params[:token].to_s)
    redirect_to new_subscriber_path, alert: "Invalid confirmation link." unless @subscriber
  end

  def complete_confirmation
    subscriber = Subscriber.find_by(token: params[:token].to_s)
    return redirect_to(new_subscriber_path, alert: "Invalid confirmation link.") unless subscriber

    subscriber.confirm! unless subscriber.confirmed?
    render :confirmed
  end

  def unsubscribe
    subscriber = Subscriber.find_by!(token: params[:token])
    subscriber.destroy
    render :unsubscribe
  rescue ActiveRecord::RecordNotFound
    redirect_to new_subscriber_path, alert: "Invalid unsubscribe link."
  end

  def one_click_unsubscribe
    Subscriber.find_by(token: params[:token].to_s)&.destroy
    head :ok
  end

  private
    def send_confirmation(subscriber)
      if Subscriber.confirmation_cap_reached?
        Rails.logger.warn("Subscriber confirmation cap #{Subscriber::CONFIRMATION_CAPS.transform_keys(&:inspect)} reached; confirmation not sent")
        return
      end

      subscriber.update!(confirmation_sent_at: Time.current)
      SubscriberMailer.with(subscriber: subscriber).confirmation.deliver_later
    end
end
