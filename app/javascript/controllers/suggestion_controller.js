import { Controller } from "@hotwired/stimulus"

// Shows the suggested status as metrics are rated. The server works out the
// real one when feedback is submitted (see Evaluation#suggested_status).
export default class extends Controller {
  static targets = [ "metric", "name", "face" ]
  static values = { statuses: Array }

  connect() {
    this.update()
  }

  update() {
    const rated = this.metricTargets
      .map(metric => ({ weight: Number(metric.dataset.weight), value: Number(metric.querySelector(":checked")?.value) }))
      .filter(({ value }) => value)
    if (rated.length === 0) return

    const weight = rated.reduce((sum, metric) => sum + metric.weight, 0)
    const total = rated.reduce((sum, metric) => sum + metric.weight * metric.value, 0)
    const average = Math.round(total * 10 / weight) / 10
    const { name } = this.statusesValue.find(status => average >= status.from)

    this.nameTarget.textContent = name
    this.faceTargets.forEach(face => face.toggleAttribute("data-suggested", face.dataset.name === name))
  }
}
