import { Controller } from "@hotwired/stimulus"
import { addRow, removeRow } from "controllers/rows_controller"

// Keeps metric weights totaling 100%.
export default class extends Controller {
  static targets = [ "list", "template", "row", "total" ]

  connect() {
    this.showTotal()
  }

  add() {
    addRow(this.listTarget, this.templateTarget, "888888")
    this.splitEvenly()
  }

  // Weights reset to even, unless this one was cleared and the rest total 100.
  remove(event) {
    const row = event.currentTarget.closest("[data-row]")
    const wasCleared = !Number(this.weightOf(row).value)
    removeRow(row)
    if (wasCleared && this.total === 100) this.showTotal()
    else this.splitEvenly()
  }

  splitEvenly() {
    const rows = this.keptRows
    const share = Math.floor(100 / rows.length)
    const leftover = 100 % rows.length
    rows.forEach((row, index) => this.weightOf(row).value = index < leftover ? share + 1 : share)
    this.showTotal()
  }

  showTotal() {
    this.totalTarget.textContent = this.total === 100 ? "Total: 100%" : `Total: ${this.total}%. It needs to be 100%.`
  }

  get total() {
    return this.keptRows.reduce((sum, row) => sum + Number(this.weightOf(row).value), 0)
  }

  get keptRows() {
    return this.rowTargets.filter(row => row.isConnected && !row.hidden)
  }

  weightOf(row) {
    return row.querySelector("[data-weight]")
  }
}
