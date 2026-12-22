import { Controller } from "@hotwired/stimulus"

// The page nav item is a link so a person without JavaScript can still open
// the manage page. With JavaScript, the click stays on the page and the
// modal's document listener opens the dialog.
export default class extends Controller {
  keep(event) {
    event.preventDefault()
  }
}
