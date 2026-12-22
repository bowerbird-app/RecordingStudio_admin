import { Controller } from "@hotwired/stimulus"

// A saved widget returns to the manage list. Clear the in-memory back stack
// so the modal does not offer a back button to the picker we just left.
export default class extends Controller {
  connect() {
    const modal = this.element.closest("[data-controller~='flat-pack--navigable']")
    if (!modal || !this.application) return

    const navigable = this.application.getControllerForElementAndIdentifier(modal, "flat-pack--navigable")
    if (!navigable) return

    navigable.stack = []
    navigable.currentUrl = navigable.srcValue
    if (typeof navigable.updateBackButton === "function") navigable.updateBackButton()
    if (typeof navigable.applyScreenChrome === "function") navigable.applyScreenChrome()
    // A stream response updates this frame without a frame load. The navigable
    // controller shows its loading state on the request and only clears it when
    // the response event still names this frame. Reveal the list ourselves.
    if (typeof navigable.hideLoading === "function") navigable.hideLoading()
  }
}
