
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "item", "domain", "empty", "count"]

  filter() {
    const query = this.inputTarget.value
      .trim()
      .toLocaleLowerCase("fr")

    let visibleItems = 0

    this.itemTargets.forEach((item) => {
      const content = item.textContent.toLocaleLowerCase("fr")
      const domain = (item.dataset.curriculumSearchDomainValue || "")
        .toLocaleLowerCase("fr")
      const subject = (item.dataset.curriculumSearchSubjectValue || "")
        .toLocaleLowerCase("fr")

      const matches =
        content.includes(query) ||
        domain.includes(query) ||
        subject.includes(query)

      item.hidden = !matches

      if (matches) visibleItems++
    })

    this.domainTargets.forEach((domain) => {
      const visibleObjectives = domain.querySelectorAll(
        '[data-curriculum-search-target="item"]:not([hidden])'
      )

      domain.hidden = visibleObjectives.length === 0
    })

    if (this.hasEmptyTarget) {
      this.emptyTarget.hidden = visibleItems > 0
    }

    if (this.hasCountTarget) {
      this.countTarget.textContent =
        `${visibleItems} objectif${visibleItems > 1 ? "s" : ""} trouvé${visibleItems > 1 ? "s" : ""}`
    }
  }
}
