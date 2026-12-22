import { Controller } from "@hotwired/stimulus"

// Filters the add-widget list in place. Never writes the browser address bar.
export default class extends Controller {
  static targets = ["item", "group", "empty"]

  filter(event) {
    const query = (event.target.value || "").trim().toLowerCase()
    let visible = 0

    this.itemTargets.forEach((item) => {
      const show = query === "" || (item.dataset.searchText || "").toLowerCase().includes(query)
      item.hidden = !show
      if (show) visible += 1
    })

    this.groupTargets.forEach((group) => {
      group.hidden = !group.querySelector("[data-recording-studio-admin--widget-picker-target='item']:not([hidden])")
    })

    if (this.hasEmptyTarget) this.emptyTarget.hidden = visible !== 0
  }
}
