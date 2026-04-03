import { Controller } from "@hotwired/stimulus"

// Handles size/color variant selection on product pages
export default class extends Controller {
  static targets = ["variantId", "price", "sizeBtn", "colorBtn"]
  static values = { variants: Array }

  select(event) {
    const btn = event.currentTarget
    const type = btn.dataset.type

    // Toggle active state
    if (type === "size") {
      this.sizeBtnTargets.forEach(b => b.classList.remove("ring-2", "ring-primary"))
    } else {
      this.colorBtnTargets.forEach(b => b.classList.remove("ring-2", "ring-primary"))
    }
    btn.classList.add("ring-2", "ring-primary")

    this.updateVariant()
  }

  updateVariant() {
    const activeSize = this.sizeBtnTargets.find(b => b.classList.contains("ring-primary"))
    const activeColor = this.colorBtnTargets.find(b => b.classList.contains("ring-primary"))

    if (!activeSize || !activeColor) return

    const size = activeSize.dataset.value
    const color = activeColor.dataset.value

    const variant = this.variantsValue.find(v =>
      v.size === size && v.color === color && v.in_stock
    )

    if (variant) {
      this.variantIdTarget.value = variant.id
      this.priceTarget.textContent = `$${(variant.price_cents / 100).toFixed(2)}`
    }
  }
}
