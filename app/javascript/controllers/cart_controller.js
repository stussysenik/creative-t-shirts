import { Controller } from "@hotwired/stimulus"

// Handles cart quantity updates
export default class extends Controller {
  static targets = ["quantity"]

  increment() {
    const input = this.quantityTarget
    const max = parseInt(input.max) || 10
    const current = parseInt(input.value) || 1
    if (current < max) {
      input.value = current + 1
      this.submit()
    }
  }

  decrement() {
    const input = this.quantityTarget
    const current = parseInt(input.value) || 1
    if (current > 1) {
      input.value = current - 1
      this.submit()
    }
  }

  submit() {
    this.element.closest("form").requestSubmit()
  }
}
