class SubscriberMailer < ApplicationMailer
  def confirmation
    @subscriber = params[:subscriber]
    mail(to: @subscriber.email, subject: "Confirm your subscription to blog.carter2099.com")
  end

  def new_post
    @subscriber = params[:subscriber]
    @post = params[:post]
    @content = MarkdownRenderer.render_file(@post.path)
    list_unsubscribe_headers
    mail(to: @subscriber.email, subject: "New post: #{@post.title}")
  end

  def new_review
    @subscriber = params[:subscriber]
    @review = params[:review]
    @content = @review.path.present? ? MarkdownRenderer.render_file(@review.path) : nil
    list_unsubscribe_headers
    mail(to: @subscriber.email, subject: "New review: #{@review.title}")
  end

  private
    # RFC 2369 + RFC 8058 one-click unsubscribe; the URL also serves the GET unsubscribe page.
    def list_unsubscribe_headers
      headers["List-Unsubscribe"] = "<#{unsubscribe_subscriber_url(token: @subscriber.token)}>"
      headers["List-Unsubscribe-Post"] = "List-Unsubscribe=One-Click"
    end
end
