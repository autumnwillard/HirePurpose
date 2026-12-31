import { Controller } from "@hotwired/stimulus"

// Adds and removes rows in a form. Saved rows are hidden and marked for removal.
export default class extends Controller {
  static targets = [ "list", "template" ]
  static values = { placeholder: String }

  add() {
    addRow(this.listTarget, this.templateTarget, this.placeholderValue)
  }

  remove(event) {
    removeRow(event.currentTarget.closest("[data-row]"))
  }
}

let nextIndex = Date.now()

export function addRow(list, template, placeholder) {
  const html = placeholder ? template.innerHTML.replaceAll(placeholder, nextIndex++) : template.innerHTML
  list.insertAdjacentHTML("beforeend", html)
  list.lastElementChild.querySelector("input:not([type=hidden])")?.focus()
}

export function removeRow(row) {
  const isSaved = row.nextElementSibling?.matches("input[type=hidden][name$='[id]']")
  if (!isSaved) return row.remove()

  row.querySelector("[data-destroy]").value = "1"
  row.hidden = true
  row.querySelectorAll("[required]").forEach(input => input.required = false)
}
