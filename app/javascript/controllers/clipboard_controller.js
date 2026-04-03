import { Controller } from "@hotwired/stimulus"

// Copy text to clipboard (referral links, etc.)
export default class extends Controller {
  static targets = ["source"]

  copy() {
    navigator.clipboard.writeText(this.sourceTarget.value || this.sourceTarget.textContent)
    this.element.querySelector("[data-clipboard-feedback]")?.classList?.remove("hidden")
    setTimeout(() => {
      this.element.querySelector("[data-clipboard-feedback]")?.classList?.add("hidden")
    }, 2000)
  }
}
