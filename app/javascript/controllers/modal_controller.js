import { Controller } from "@hotwired/stimulus"

// Opens a <dialog>: either the target inside, or the element itself.
export default class extends Controller {
  static targets = [ "dialog" ]

  open() {
    const dialog = this.hasDialogTarget ? this.dialogTarget : this.element
    if (!dialog.open) dialog.showModal()
  }

  // Keeps an open dialog out of Turbo's page cache.
  disconnect() {
    const dialog = this.hasDialogTarget ? this.dialogTarget : this.element
    if (dialog.open) dialog.close()
  }
}
