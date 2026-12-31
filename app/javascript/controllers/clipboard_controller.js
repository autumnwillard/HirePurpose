import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { text: String }

  async copy(event) {
    const button = event.currentTarget
    try {
      await navigator.clipboard.writeText(this.textValue)
      button.textContent = "Copied"
    } catch {
      window.prompt("Copy this link:", this.textValue)
    }
  }
}
