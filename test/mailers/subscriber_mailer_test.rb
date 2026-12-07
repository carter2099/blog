require "test_helper"

class SubscriberMailerTest < ActionMailer::TestCase
  setup do
    @subscriber = subscribers(:confirmed)
    @markdown = Tempfile.new([ "post", ".md" ])
    @markdown.write("# Hello\n\nBody")
    @markdown.close
  end

  teardown { @markdown.unlink }

  test "new_post carries one-click List-Unsubscribe headers" do
    mail = SubscriberMailer.with(subscriber: @subscriber, post: Post.new(title: "Hello", path: @markdown.path)).new_post

    assert_list_unsubscribe mail
  end

  test "new_review carries one-click List-Unsubscribe headers" do
    review = Review.new(title: "Dune", review_type: review_types(:movie), rating: 8)
    mail = SubscriberMailer.with(subscriber: @subscriber, review: review).new_review

    assert_list_unsubscribe mail
  end

  test "confirmation links to the confirm page" do
    mail = SubscriberMailer.with(subscriber: @subscriber).confirmation

    assert_includes mail.text_part.body.to_s, "/subscribe/confirm/#{@subscriber.token}"
    assert_nil mail["List-Unsubscribe"]
  end

  private
    def assert_list_unsubscribe(mail)
      assert_equal "<http://example.com/unsubscribe/#{@subscriber.token}>", mail["List-Unsubscribe"].value
      assert_equal "List-Unsubscribe=One-Click", mail["List-Unsubscribe-Post"].value
    end
end
