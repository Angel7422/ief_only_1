import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["track", "dots"]

  connect() {
    this.index = 0
    this.renderDots()
    this.update()
  }

  get cards() {
    return Array.from(this.trackTarget.children)
  }

  get visibleCount() {
    const width = this.trackTarget.clientWidth
    const cardWidth = this.cards[0].getBoundingClientRect().width
    return Math.max(1, Math.floor(width / cardWidth))
  }

  get maxIndex() {
    return Math.max(0, this.cards.length - this.visibleCount)
  }

  next() {
    this.index = this.index >= this.maxIndex ? 0 : this.index + 1
    this.update()
  }

  previous() {
    this.index = this.index <= 0 ? this.maxIndex : this.index - 1
    this.update()
  }

  goTo(event) {
    this.index = Number(event.currentTarget.dataset.index)
    this.update()
  }

  renderDots() {
    this.dotsTarget.innerHTML = ""

    for (let index = 0; index <= this.maxIndex; index++) {
      const dot = document.createElement("button")
      dot.type = "button"
      dot.dataset.index = index
      dot.dataset.action = "dashboard-steps-carousel#goTo"
      dot.setAttribute("aria-label", `Afficher la position ${index + 1}`)
      this.dotsTarget.appendChild(dot)
    }
  }

  update() {
    const card = this.cards[0]
    const gap = parseFloat(getComputedStyle(this.trackTarget).gap) || 0
    const offset = this.index * (card.getBoundingClientRect().width + gap)

    this.trackTarget.style.transform = `translateX(-${offset}px)`

    Array.from(this.dotsTarget.children).forEach((dot, index) => {
      dot.classList.toggle("active", index === this.index)
    })
  }
}