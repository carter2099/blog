import { Controller } from "@hotwired/stimulus"

// The server rejects proofs used sooner than SubscriptionProof::MIN_AGE (2 s) after issue.
const MIN_AGE_MS = 2500

// Fills the subscribe form's proof field with a signed token from the server.
// Signup bots post the scraped form without running JavaScript, so they never get one.
export default class extends Controller {
  static targets = ["proof"]
  static values = { url: String }

  connect() {
    this.pending = this.fetchProof()
  }

  async fetchProof() {
    try {
      const response = await fetch(this.urlValue, { headers: { Accept: "application/json" }, credentials: "same-origin" })
      if (!response.ok) return
      this.proofTarget.value = (await response.json()).token
      this.issuedAt = Date.now()
    } catch {
      // Leave the field empty; the server explains the rejection.
    }
  }

  async submit(event) {
    if (this.resubmitting) return
    if (this.proofTarget.value && Date.now() - this.issuedAt >= MIN_AGE_MS) return

    event.preventDefault()
    this.resubmitting = true
    await this.pending
    if (!this.proofTarget.value) await this.fetchProof()
    const wait = MIN_AGE_MS - (Date.now() - (this.issuedAt ?? 0))
    if (wait > 0) await new Promise((resolve) => setTimeout(resolve, wait))
    this.element.requestSubmit(event.submitter)
  }
}
