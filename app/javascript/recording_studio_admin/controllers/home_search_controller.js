import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "item", "results", "emptySearch", "emptySections", "status", "type"]

  static values = {
    type: { type: String, default: "all" },
    resultsOne: String,
    resultsOther: String,
    emptySearch: String
  }

  connect() {
    this.apply()
  }

  filter(event) {
    if (event && this.hasTypeTarget && event.target === this.typeTarget) {
      this.typeValue = this.typeTarget.value
    }

    this.apply()
    if (event) this.writeUrl()
  }

  selectType(event) {
    const select = event && event.currentTarget
    if (select && typeof select.value === "string") this.typeValue = select.value
    this.apply()
    if (event) this.writeUrl()
  }

  preventSubmit(event) {
    event.preventDefault()
  }

  apply() {
    const query = this.query
    const type = this.normalizedType()
    const visible = []
    const concealed = []

    this.itemTargets.forEach((item) => {
      if (this.shows(item, query, type)) visible.push(item)
      else concealed.push(item)
    })

    visible.sort((left, right) => this.compare(left, right, query))
    this.place(visible, concealed)
    this.toggleEmpty(query, visible.length)
    this.markType(type)
    this.announce(query, visible.length)
  }

  shows(item, query, type) {
    if (item.dataset.browseSection === "true") return query.length === 0
    if (query.length === 0) return item.dataset.type === "link"

    const searchText = item.dataset.searchText || ""
    if (!searchText.includes(query)) return false
    if (type === "all") return true

    return `${item.dataset.type}s` === type
  }

  compare(left, right, query) {
    if (query.length === 0) return this.compareBrowse(left, right)

    const rank = this.matchRank(left, query) - this.matchRank(right, query)
    if (rank !== 0) return rank

    return this.compareText(this.downcasedTitle(left), this.downcasedTitle(right))
      || this.compareText(left.dataset.key || "", right.dataset.key || "")
  }

  compareBrowse(left, right) {
    const leftBrowse = left.dataset.browseSection === "true" ? 1 : 0
    const rightBrowse = right.dataset.browseSection === "true" ? 1 : 0
    if (leftBrowse !== rightBrowse) return leftBrowse - rightBrowse

    const leftTitle = leftBrowse === 1 ? (left.dataset.title || "") : this.downcasedTitle(left)
    const rightTitle = rightBrowse === 1 ? (right.dataset.title || "") : this.downcasedTitle(right)

    return this.compareText(leftTitle, rightTitle)
      || this.compareText(left.dataset.key || "", right.dataset.key || "")
  }

  matchRank(item, query) {
    const title = this.downcasedTitle(item)
    if (title === query) return 0
    if (title.startsWith(query)) return 1
    if (title.includes(query)) return 2

    return 3
  }

  place(visible, concealed) {
    if (!this.hasResultsTarget) {
      visible.forEach((item) => { item.hidden = false })
      concealed.forEach((item) => { item.hidden = true })
      return
    }

    visible.forEach((item) => {
      item.hidden = false
      this.resultsTarget.appendChild(item)
    })
    concealed.forEach((item) => {
      item.hidden = true
      this.resultsTarget.appendChild(item)
    })
    this.resultsTarget.hidden = visible.length === 0
  }

  toggleEmpty(query, count) {
    if (this.hasEmptySearchTarget) {
      this.emptySearchTarget.hidden = query.length === 0 || count > 0
    }

    if (!this.hasEmptySectionsTarget) return

    const hasBrowseSections = this.itemTargets.some((item) => item.dataset.browseSection === "true")
    this.emptySectionsTarget.hidden = query.length > 0 || hasBrowseSections
  }

  markType(type) {
    if (!this.hasTypeTarget) return
    if (this.typeTarget.value !== type) this.typeTarget.value = type
  }

  announce(query, count) {
    if (!this.hasStatusTarget) return

    const text = this.announcement(query, count)
    if (this.statusTarget.textContent !== text) this.statusTarget.textContent = text
  }

  announcement(query, count) {
    if (query.length > 0 && count === 0) return this.emptySearchValue || ""
    if (count === 1) return this.resultsOneValue || ""

    return (this.resultsOtherValue || "").replaceAll("%{count}", String(count))
  }

  writeUrl() {
    if (!this.syncsAddressBar()) return

    const url = new URL(window.location.href)
    const query = this.query
    if (query.length > 0) url.searchParams.set("q", query)
    else url.searchParams.delete("q")

    const type = this.normalizedType()
    if (type === "all") url.searchParams.delete("type")
    else url.searchParams.set("type", type)

    const next = `${url.pathname}${url.search}${url.hash}`
    const current = `${window.location.pathname}${window.location.search}${window.location.hash}`
    if (next === current) return

    window.history.replaceState(window.history.state, "", next)
  }

  // A full page keeps ?q= and type= in the address bar. The same menu inside a
  // FlatPack modal must not replace the host page URL.
  syncsAddressBar() {
    const root = this.element
    if (!root || typeof root.closest !== "function") return true

    return !root.closest("[role='dialog'], [data-controller~='flat-pack--modal']")
  }

  normalizedType() {
    const type = this.typeValue || "all"
    return ["sections", "screens", "links"].includes(type) ? type : "all"
  }

  downcasedTitle(item) {
    return (item.dataset.title || "").toLowerCase()
  }

  compareText(left, right) {
    if (left < right) return -1
    if (left > right) return 1

    return 0
  }

  get query() {
    const field = this.searchField()
    if (!field || typeof field.value !== "string") return ""

    return field.value.trim().toLowerCase()
  }

  searchField() {
    const root = this.element
    if (root && typeof root.querySelector === "function") {
      const named = root.querySelector("input[name='q']")
      if (named) return named
    }

    if (this.hasInputTarget) return this.inputTarget

    return null
  }
}
