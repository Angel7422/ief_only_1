import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.modal = window.bootstrap.Modal.getOrCreateInstance(this.element)

    this.handleHidden = () => {
      this.element.closest("turbo-frame").replaceChildren()
    }

    this.element.addEventListener(
      "hidden.bs.modal",
      this.handleHidden
    )

    this.modal.show()
  }

  disconnect() {
    this.element.removeEventListener(
      "hidden.bs.modal",
      this.handleHidden
    )

    this.modal?.dispose()
  }
}