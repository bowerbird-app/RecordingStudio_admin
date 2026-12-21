# frozen_string_literal: true

require "test_helper"
require "open3"
require "tmpdir"

class HomeSearchControllerJsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_typing_filters_and_reorders_without_a_request
    source = File.read(File.join(ROOT, "app/javascript/recording_studio_admin/controllers/home_search_controller.js"))
    source = source.sub(
      'import { Controller } from "@hotwired/stimulus"',
      "class Controller {}"
    ).sub("export default class", "export class HomeSearchController")

    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "home_search_controller.mjs"), source)
      File.write(File.join(dir, "check.mjs"), CHECK_SCRIPT)
      stdout, stderr, status = Open3.capture3("node", File.join(dir, "check.mjs"))

      assert status.success?, "#{stdout}\n#{stderr}"
      assert_includes stdout, "filtered-without-request"
    end
  end

  CHECK_SCRIPT = <<~JS.gsub("COUNT_TOKEN", ["%", "{count}"].join)
    import { HomeSearchController } from "./home_search_controller.mjs"

    let requests = 0
    globalThis.fetch = () => { requests += 1 }
    globalThis.XMLHttpRequest = function XMLHttpRequest() { requests += 1 }

    const replacements = []
    const location = new URL("http://example.test/admin?anchor_url=http%3A%2F%2Fexample.test%2F")
    globalThis.window = {
      location,
      history: {
        state: { position: 1 },
        replaceState(state, _title, next) {
          replacements.push(String(next))
          this.state = state
        }
      }
    }

    function row({ title, searchText, type, key, browseSection = false }) {
      return {
        hidden: false,
        dataset: {
          title,
          searchText,
          type,
          key,
          browseSection: browseSection ? "true" : ""
        }
      }
    }

    const items = [
      row({ title: "Notes", searchText: "notes how to install", type: "link", key: "notes" }),
      row({ title: "Reinstall", searchText: "reinstall again", type: "section", key: "reinstall" }),
      row({ title: "Install guide", searchText: "install guide mounting", type: "link", key: "guide" }),
      row({ title: "Install", searchText: "install shortcut", type: "link", key: "exact" }),
      row({ title: "Jobs", searchText: "jobs queues", type: "section", key: "jobs" }),
      row({ title: "Install log", searchText: "install log", type: "screen", key: "log" }),
      row({ title: "Docs", searchText: "", type: "section", key: "docs", browseSection: true }),
      row({ title: "Status", searchText: "status uptime", type: "link", key: "status" })
    ]
    const list = {
      hidden: false,
      children: [],
      appendChild(node) {
        const index = this.children.indexOf(node)
        if (index >= 0) this.children.splice(index, 1)
        this.children.push(node)
      }
    }
    const input = { value: "" }
    const status = { textContent: "" }
    const emptySearch = { hidden: true }
    const emptySections = { hidden: true }
    const typeSelect = { value: "all" }

    const controller = new HomeSearchController()
    controller.element = {
      querySelector(selector) {
        if (selector === "input[name='q']") return input
        return null
      }
    }
    controller.itemTargets = items
    controller.hasResultsTarget = true
    controller.resultsTarget = list
    controller.hasInputTarget = true
    controller.inputTarget = {}
    controller.hasStatusTarget = true
    controller.statusTarget = status
    controller.hasEmptySearchTarget = true
    controller.emptySearchTarget = emptySearch
    controller.hasEmptySectionsTarget = true
    controller.emptySectionsTarget = emptySections
    controller.hasTypeTarget = true
    controller.typeTarget = typeSelect
    controller.typeValue = "all"
    controller.resultsOneValue = "1 result"
    controller.resultsOtherValue = "COUNT_TOKEN results"
    controller.emptySearchValue = "Nothing matches that search."

    controller.connect()
    const browseKeys = list.children.filter((item) => !item.hidden).map((item) => item.dataset.key)
    if (browseKeys.join(",") !== "exact,guide,notes,status,docs") {
      throw new Error(`browse order ${browseKeys.join(",")}`)
    }
    if (!items.find((item) => item.dataset.key === "log").hidden) throw new Error("screen shown while browsing")
    if (!items.find((item) => item.dataset.key === "reinstall").hidden) throw new Error("admin section shown while browsing")
    if (items.find((item) => item.dataset.key === "docs").hidden) throw new Error("browse section hidden")
    if (replacements.length !== 0) throw new Error("connect wrote the url")
    if (requests !== 0) throw new Error("connect requested")

    input.value = " Install "
    controller.filter({ type: "input" })
    const ranked = list.children.filter((item) => !item.hidden).map((item) => item.dataset.key)
    if (ranked.join(",") !== "exact,guide,log,reinstall,notes") {
      throw new Error(`rank order ${ranked.join(",")}`)
    }
    if (!items.find((item) => item.dataset.key === "jobs").hidden) throw new Error("jobs matched install")
    if (!items.find((item) => item.dataset.key === "docs").hidden) throw new Error("browse section stayed visible")
    if (emptySearch.hidden !== true) throw new Error("empty search shown")
    if (status.textContent !== "5 results") throw new Error(`status ${status.textContent}`)
    if (replacements.at(-1) !== "/admin?anchor_url=http%3A%2F%2Fexample.test%2F&q=install") {
      throw new Error(`url ${replacements.at(-1)}`)
    }
    if (requests !== 0) throw new Error("typing requested")

    typeSelect.value = "screens"
    controller.filter({ type: "input", target: typeSelect })
    if (typeSelect.value !== "screens") throw new Error(`select input reset type to ${typeSelect.value}`)
    if (controller.typeValue !== "screens") throw new Error(`select input left type ${controller.typeValue}`)
    const screensChange = { currentTarget: typeSelect, target: typeSelect }
    controller.selectType(screensChange)
    const screens = list.children.filter((item) => !item.hidden).map((item) => item.dataset.key)
    if (screens.join(",") !== "log") throw new Error(`screens ${screens.join(",")}`)
    if (typeSelect.value !== "screens") throw new Error(`type select ${typeSelect.value}`)
    if (replacements.at(-1) !== "/admin?anchor_url=http%3A%2F%2Fexample.test%2F&q=install&type=screens") {
      throw new Error(`type url ${replacements.at(-1)}`)
    }

    typeSelect.value = "all"
    controller.selectType({ currentTarget: typeSelect })
    const allAgain = list.children.filter((item) => !item.hidden).map((item) => item.dataset.key)
    if (allAgain.join(",") !== "exact,guide,log,reinstall,notes") throw new Error(`all ${allAgain.join(",")}`)
    if (replacements.at(-1) !== "/admin?anchor_url=http%3A%2F%2Fexample.test%2F&q=install") {
      throw new Error(`cleared type url ${replacements.at(-1)}`)
    }

    input.value = "zzzz"
    controller.filter({ type: "input" })
    if (list.children.some((item) => !item.hidden)) throw new Error("zzzz matched a row")
    if (list.hidden !== true) throw new Error("empty list stayed visible")
    if (emptySearch.hidden !== false) throw new Error("empty search stayed hidden")
    if (status.textContent !== "Nothing matches that search.") throw new Error(status.textContent)

    input.value = ""
    controller.typeValue = "screens"
    controller.filter({ type: "input" })
    const cleared = list.children.filter((item) => !item.hidden).map((item) => item.dataset.key)
    if (cleared.join(",") !== "exact,guide,notes,status,docs") throw new Error(`cleared ${cleared.join(",")}`)
    if (requests !== 0) throw new Error(`requests ${requests}`)

    const submit = { prevented: false, preventDefault() { this.prevented = true } }
    controller.preventSubmit(submit)
    if (!submit.prevented) throw new Error("submit was not cancelled")

    const beforeModal = replacements.length
    controller.typeValue = "all"
    typeSelect.value = "all"
    controller.element.closest = (selector) => {
      if (String(selector).includes("dialog") || String(selector).includes("flat-pack--modal")) {
        return { id: "admin-menu" }
      }
      return null
    }
    input.value = "guide"
    controller.filter({ type: "input" })
    if (replacements.length !== beforeModal) {
      throw new Error(`modal wrote the url ${replacements.at(-1)}`)
    }
    const modalRanked = list.children.filter((item) => !item.hidden).map((item) => item.dataset.key)
    if (modalRanked.join(",") !== "guide") throw new Error(`modal filter ${modalRanked.join(",")}`)

    controller.element.closest = () => null
    input.value = "install"
    controller.filter({ type: "input" })
    if (replacements.at(-1) !== "/admin?anchor_url=http%3A%2F%2Fexample.test%2F&q=install") {
      throw new Error(`page url after modal ${replacements.at(-1)}`)
    }

    console.log("filtered-without-request")
  JS
end
