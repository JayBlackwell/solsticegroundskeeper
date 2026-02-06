import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = {
    url: String,
    date: String
  }

  connect() {
    this.sortable = Sortable.create(this.element, {
      animation: 150,
      handle: '.batch-drag-handle',
      ghostClass: 'batch-sortable-ghost',
      dragClass: 'batch-sortable-drag',
      onEnd: this.end.bind(this)
    })
  }

  end(event) {
    // Get the new order of priorities
    const priorities = Array.from(this.element.querySelectorAll('[data-batch-priority]'))
      .map(el => el.dataset.batchPriority)

    // Send the new order to the server
    fetch(this.urlValue, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify({
        priorities: priorities,
        date: this.dateValue
      })
    })
    .then(response => {
      if (response.ok) {
        // Reload the page to reflect new batch numbers
        window.location.reload()
      } else {
        console.error('Failed to update batch order')
        // Revert the change
        this.sortable.option("disabled", true)
        setTimeout(() => this.sortable.option("disabled", false), 100)
      }
    })
    .catch(error => {
      console.error('Error:', error)
    })
  }

  disconnect() {
    if (this.sortable) {
      this.sortable.destroy()
    }
  }
}
