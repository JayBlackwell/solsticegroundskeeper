import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  connect() {
    this.sortable = Sortable.create(this.element, {
      animation: 150,
      handle: '.nav-link',
      ghostClass: 'sortable-ghost',
      dragClass: 'sortable-drag',
      onEnd: this.onEnd.bind(this)
    })
  }

  disconnect() {
    if (this.sortable) {
      this.sortable.destroy()
    }
  }

  onEnd(event) {
    const items = this.element.querySelectorAll('.nav-item')
    const order = Array.from(items).map(item => item.dataset.navKey)

    this.saveOrder(order)
  }

  saveOrder(order) {
    const csrfToken = document.querySelector('meta[name="csrf-token"]').content

    fetch('/user_preferences/update_nav_order', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': csrfToken
      },
      body: JSON.stringify({ order: order })
    })
    .then(response => response.json())
    .then(data => {
      if (data.success) {
        console.log('Navigation order saved successfully')
      }
    })
    .catch(error => console.error('Error saving navigation order:', error))
  }
}
