
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["subject", "objective", "schoolYear"]
  static values = { childId: Number }
  connect() {
    this.filter()
  }

  async changeSchoolYear() {
    const schoolYearId = this.schoolYearTarget.value

    if (!schoolYearId) return

    const url = `/children/${this.childIdValue}/learning_progresses/objectives?school_year_id=${schoolYearId}`

    const response = await fetch(url, {
      headers: {
        "Accept": "text/html"
      }
    })

    if (!response.ok) {
      console.error("Erreur lors du chargement des objectifs")
      return
    }

    const html = await response.text()

    this.objectiveTarget.innerHTML =
      '<option value="">Choisir un objectif</option>' + html

    this.filter()
  }

  filter() {
    const selectedSubject = this.subjectTarget.value

    Array.from(this.objectiveTarget.options).forEach((option) => {
      if (!option.value) return

      const objectiveSubject = option.dataset.subjectId

      const matches = selectedSubject === "" ||
                      objectiveSubject === selectedSubject

      option.hidden = !matches
      option.disabled = !matches
    })

    const selectedOption = this.objectiveTarget.selectedOptions[0]

    if (selectedOption && selectedOption.disabled) {
      this.objectiveTarget.value = ""
    }
  }
}
