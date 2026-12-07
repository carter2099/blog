require "test_helper"

class SubscribersControllerTest < ActionDispatch::IntegrationTest
  test "new renders the proof field, honeypot and noscript note" do
    get new_subscriber_path

    assert_response :success
    assert_select "form[data-controller='subscribe-proof'] input[type=hidden][name=proof]"
    assert_select "input[name=website][tabindex='-1'][autocomplete=off]"
    assert_select "noscript"
  end

  test "proof endpoint issues an uncacheable token" do
    get subscriber_proof_path

    assert_response :success
    assert_includes response.headers["Cache-Control"], "no-store"
    assert response.parsed_body["token"].present?
  end

  test "new signup with a valid proof enqueues one confirmation" do
    assert_enqueued_emails 1 do
      assert_difference "Subscriber.count", 1 do
        subscribe "New@Example.com"
      end
    end

    assert_redirected_to new_subscriber_path
    assert_not_nil Subscriber.find_by!(email: "new@example.com").confirmation_sent_at
  end

  test "missing proof sends nothing" do
    assert_no_signup { post new_subscriber_path, params: { email: "new@example.com" } }
    assert_response :unprocessable_entity
  end

  test "forged proof sends nothing" do
    assert_no_signup { post new_subscriber_path, params: { email: "new@example.com", proof: "forged--token" } }
    assert_response :unprocessable_entity
  end

  test "non-string proof sends nothing" do
    assert_no_signup { post new_subscriber_path, params: { email: "new@example.com", proof: { a: "b" } } }
    assert_response :unprocessable_entity
  end

  test "proof used too soon after issue sends nothing" do
    assert_no_signup { subscribe "new@example.com", wait: 0.5.seconds }
    assert_response :unprocessable_entity
  end

  test "expired proof sends nothing" do
    assert_no_signup { subscribe "new@example.com", wait: 3.hours }
    assert_response :unprocessable_entity
  end

  test "filled honeypot sends nothing but looks like success" do
    assert_no_signup { subscribe "new@example.com", website: "http://spam.example" }
    assert_redirected_to new_subscriber_path
    assert_equal SubscribersController::NEUTRAL_NOTICE, flash[:notice]
  end

  test "invalid email is rejected without mail" do
    assert_no_signup { subscribe "not-an-email" }
    assert_response :unprocessable_entity
  end

  test "resubmitting a pending address within 24 hours sends nothing" do
    pending = subscribers(:pending)

    assert_no_enqueued_emails { subscribe pending.email }

    assert_redirected_to new_subscriber_path
    assert_equal SubscribersController::NEUTRAL_NOTICE, flash[:notice]
  end

  test "resubmitting a pending address after 24 hours resends once" do
    lapsed = subscribers(:lapsed)

    assert_enqueued_emails(1) { subscribe lapsed.email }
    assert_no_enqueued_emails { subscribe lapsed.email }
  end

  test "confirmed address gets the neutral notice and no mail" do
    assert_no_enqueued_emails { subscribe subscribers(:confirmed).email }

    assert_redirected_to new_subscriber_path
    assert_equal SubscribersController::NEUTRAL_NOTICE, flash[:notice]
  end

  test "hourly global cap stops confirmation mail" do
    cap = Subscriber::CONFIRMATION_CAPS.fetch(1.hour)
    cap.times { |i| Subscriber.create!(email: "recent#{i}@example.com", confirmation_sent_at: 10.minutes.ago) }

    assert_no_signup { subscribe "new@example.com" }
    assert_equal SubscribersController::NEUTRAL_NOTICE, flash[:notice]
  end

  test "daily global cap stops confirmation mail" do
    cap = Subscriber::CONFIRMATION_CAPS.fetch(1.day)
    cap.times { |i| Subscriber.create!(email: "today#{i}@example.com", confirmation_sent_at: 5.hours.ago) }

    assert_no_signup { subscribe "new@example.com" }
  end

  test "rate limit applies per IPv6 /64" do
    with_memory_cache do
      5.times { |i| post new_subscriber_path, params: { email: "a#{i}@example.com" }, env: { "REMOTE_ADDR" => "2001:db8:1:1::#{i + 1}" } }
      post new_subscriber_path, params: { email: "x@example.com" }, env: { "REMOTE_ADDR" => "2001:db8:1:1::ff" }
      assert_response :too_many_requests

      post new_subscriber_path, params: { email: "y@example.com" }, env: { "REMOTE_ADDR" => "2001:db8:1:2::1" }
      assert_response :unprocessable_entity
    end
  end

  test "rate limit applies per IPv4 address" do
    with_memory_cache do
      5.times { post new_subscriber_path, params: { email: "a@example.com" }, env: { "REMOTE_ADDR" => "198.51.100.7" } }
      post new_subscriber_path, params: { email: "a@example.com" }, env: { "REMOTE_ADDR" => "198.51.100.7" }
      assert_response :too_many_requests

      post new_subscriber_path, params: { email: "a@example.com" }, env: { "REMOTE_ADDR" => "198.51.100.8" }
      assert_response :unprocessable_entity
    end
  end

  test "rate limit key groups IPv6 by /64 and keeps IPv4 whole" do
    assert_equal "2001:db8:1:1::/64", SubscribersController.rate_limit_key("2001:db8:1:1:aaaa:bbbb:cccc:dddd")
    assert_equal "198.51.100.7", SubscribersController.rate_limit_key("198.51.100.7")
    assert_equal "198.51.100.7", SubscribersController.rate_limit_key("::ffff:198.51.100.7")
  end

  test "GET confirmation link only shows a confirm button" do
    pending = subscribers(:pending)

    get confirm_subscriber_path(token: pending.token)

    assert_response :success
    assert_select "form[action=?][method=post]", confirm_subscriber_path(token: pending.token)
    assert_not pending.reload.confirmed?
  end

  test "POST confirmation confirms the subscriber" do
    pending = subscribers(:pending)

    post confirm_subscriber_path(token: pending.token)

    assert_response :success
    assert pending.reload.confirmed?
  end

  test "unknown confirmation token redirects" do
    get confirm_subscriber_path(token: "nope")
    assert_redirected_to new_subscriber_path

    post confirm_subscriber_path(token: "nope")
    assert_redirected_to new_subscriber_path
  end

  test "GET unsubscribe link still unsubscribes" do
    assert_difference("Subscriber.count", -1) { get unsubscribe_subscriber_path(token: subscribers(:confirmed).token) }
    assert_response :success
  end

  test "one-click unsubscribe POST works without a CSRF token" do
    with_forgery_protection do
      assert_difference("Subscriber.count", -1) do
        post unsubscribe_subscriber_path(token: subscribers(:confirmed).token), params: { "List-Unsubscribe" => "One-Click" }
      end
      assert_response :success

      post unsubscribe_subscriber_path(token: "unknown"), params: { "List-Unsubscribe" => "One-Click" }
      assert_response :success
    end
  end

  test "subscribe POST still requires a CSRF token" do
    with_forgery_protection do
      assert_no_signup { subscribe "new@example.com" }
      assert_response :unprocessable_entity
    end
  end

  private
    def subscribe(email, wait: 3.seconds, **extra)
      get subscriber_proof_path
      token = response.parsed_body["token"]
      travel wait
      post new_subscriber_path, params: { email: email, proof: token, **extra }
    end

    def assert_no_signup(&block)
      assert_no_enqueued_emails do
        assert_no_difference("Subscriber.count", &block)
      end
    end

    def with_memory_cache
      original = Rails.cache
      Rails.cache = ActiveSupport::Cache::MemoryStore.new
      yield
    ensure
      Rails.cache = original
    end

    def with_forgery_protection
      original = ActionController::Base.allow_forgery_protection
      ActionController::Base.allow_forgery_protection = true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = original
    end
end
