import { Controller } from "@hotwired/stimulus"

// Peels the chosen face off the row and sticks it in the big slot.
export default class extends Controller {
  static targets = [ "slot", "choice" ]

  connect() {
    this.emptyText ??= this.slotTarget.textContent
    this.show()
  }

  // Keeps the stuck face out of Turbo's page cache.
  disconnect() {
    this.slotTarget.textContent = this.emptyText
  }

  stick({ target }) {
    if (target.name !== "feedback[status]") return

    const from = this.faceOf(target)?.getBoundingClientRect()
    this.show()
    if (from) this.fly(from)
  }

  show() {
    const face = this.faceOf(this.choiceTargets.find(choice => choice.checked))
    this.slotTarget.replaceChildren(face ? face.cloneNode(true) : this.emptyText)
  }

  fly(from) {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const face = this.slotTarget.firstElementChild
    const to = face.getBoundingClientRect()
    const x = from.x + from.width / 2 - to.x - to.width / 2
    const y = from.y + from.height / 2 - to.y - to.height / 2
    const scale = from.width / face.offsetWidth

    face.animate([
      { translate: `${x}px ${y}px`, scale, rotate: "0deg" },
      { translate: `${x * 0.3}px ${y * 0.6 - 20}px`, scale: 1.15, rotate: "-22deg", offset: 0.55 },
      { translate: "0 0", scale: 0.92, rotate: "2deg", offset: 0.8 },
      { translate: "0 0", scale: 1, rotate: "-5deg" }
    ], { duration: 480, easing: "ease-out" })
  }

  faceOf(choice) {
    return choice?.closest("label").querySelector(".face")
  }
}
