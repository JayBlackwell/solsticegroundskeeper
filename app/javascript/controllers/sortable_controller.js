import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = {
    url: String,
    priority: Number
  }

  connect() {
    this.sortable = Sortable.create(this.element, {
      animation: 150,
      handle: '.drag-handle',
      ghostClass: 'sortable-ghost',
      dragClass: 'sortable-drag',
      onEnd: this.end.bind(this)
    })
  }

  end(event) {
    // Get the new order of job IDs
    const jobIds = Array.from(this.element.querySelectorAll('[data-job-id]'))
      .map(el => el.dataset.jobId)

    // Send the new order to the server
    fetch(this.urlValue, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify({
        job_ids: jobIds,
        priority: this.priorityValue
      })
    })
    .then(response => {
      if (!response.ok) {
        console.error('Failed to update job order')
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
