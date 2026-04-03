import { Controller } from "@hotwired/stimulus"

// Auto-sizes text to fit within the t-shirt chest area.
// Uses getBBox() on SVG text elements to measure, then adjusts
// font-size and line breaks until the text fits the chest bounds.
export default class extends Controller {
  static targets = ["textEl", "svg", "slug"]
  static values = {
    text: String,
    maxSize: { type: Number, default: 48 },
    minSize: { type: Number, default: 10 },
    font: { type: String, default: "Arial, Helvetica, sans-serif" }
  }

  // Chest area bounds within the 300x350 SVG viewBox
  // ~60% width centered, upper-center of the shirt body
  static CHEST_LEFT = 80
  static CHEST_RIGHT = 220
  static CHEST_TOP = 100
  static CHEST_BOTTOM = 240
  static CHEST_WIDTH = 140
  static CHEST_HEIGHT = 140

  connect() {
    this.fitText()
  }

  textValueChanged() {
    this.fitText()
  }

  // Called from admin tester input events
  inputChanged(event) {
    this.textValue = event.target.value
    this.updateSlug(event.target.value)
  }

  updateSlug(text) {
    if (!this.hasSlugTarget) return
    const slug = text.toLowerCase()
      .replace(/[^a-z0-9\s-]/g, "")
      .trim()
      .replace(/\s+/g, "-")
      .replace(/-+/g, "-")
    this.slugTarget.textContent = `/products/${slug || "..."}`
  }

  fitText() {
    const text = this.textValue.trim()
    if (!this.hasTextElTarget || !this.hasSvgTarget) return

    if (!text) {
      // Show placeholder
      this.textElTarget.textContent = ""
      const tspan = document.createElementNS("http://www.w3.org/2000/svg", "tspan")
      tspan.setAttribute("x", "150")
      tspan.setAttribute("y", "175")
      tspan.setAttribute("text-anchor", "middle")
      tspan.setAttribute("fill", "#d1d5db")
      tspan.textContent = "YOUR TEXT"
      this.textElTarget.setAttribute("font-size", "24")
      this.textElTarget.appendChild(tspan)
      return
    }

    const svgEl = this.svgTarget
    const textEl = this.textElTarget
    const maxSize = this.maxSizeValue
    const minSize = this.minSizeValue
    const chestWidth = 140
    const chestHeight = 140
    const centerX = 150
    const centerY = 170

    // Clear existing tspans
    textEl.textContent = ""

    // Try to fit text, starting with max font size and decreasing
    let fontSize = maxSize
    let lines = []

    while (fontSize >= minSize) {
      lines = this.breakLines(text, fontSize, chestWidth, svgEl, textEl)
      const totalHeight = lines.length * fontSize * 1.25

      if (totalHeight <= chestHeight) {
        // Check if all lines fit width-wise
        const allFit = lines.every(line => {
          return this.measureLine(line, fontSize, svgEl, textEl) <= chestWidth
        })

        if (allFit) break
      }

      fontSize -= 1
    }

    fontSize = Math.max(fontSize, minSize)

    // Render final lines as tspans
    textEl.textContent = ""
    textEl.setAttribute("font-size", fontSize)

    const lineHeight = fontSize * 1.25
    const totalHeight = lines.length * lineHeight
    const startY = centerY - totalHeight / 2 + lineHeight / 2

    lines.forEach((line, i) => {
      const tspan = document.createElementNS("http://www.w3.org/2000/svg", "tspan")
      tspan.setAttribute("x", centerX)
      tspan.setAttribute("y", startY + i * lineHeight)
      tspan.setAttribute("text-anchor", "middle")
      tspan.textContent = line
      textEl.appendChild(tspan)
    })
  }

  // Break text into lines that fit within maxWidth at given fontSize
  breakLines(text, fontSize, maxWidth, svgEl, textEl) {
    const words = text.split(/\s+/)
    if (words.length === 0) return [""]

    // First check if single line fits
    if (this.measureLine(text, fontSize, svgEl, textEl) <= maxWidth) {
      return [text]
    }

    // Greedy line-breaking
    const lines = []
    let currentLine = words[0]

    for (let i = 1; i < words.length; i++) {
      const testLine = currentLine + " " + words[i]
      if (this.measureLine(testLine, fontSize, svgEl, textEl) <= maxWidth) {
        currentLine = testLine
      } else {
        lines.push(currentLine)
        currentLine = words[i]
      }
    }
    lines.push(currentLine)
    return lines
  }

  // Measure the width of a line of text at a given font size using SVG
  measureLine(text, fontSize, svgEl, textEl) {
    // Temporarily set text to measure
    const originalContent = textEl.innerHTML
    const originalSize = textEl.getAttribute("font-size")

    textEl.textContent = text
    textEl.setAttribute("font-size", fontSize)

    let width = 0
    try {
      const bbox = textEl.getBBox()
      width = bbox.width
    } catch (e) {
      // getBBox can fail if element is not rendered
      width = text.length * fontSize * 0.6
    }

    // Restore
    textEl.innerHTML = originalContent
    if (originalSize) textEl.setAttribute("font-size", originalSize)

    return width
  }
}
