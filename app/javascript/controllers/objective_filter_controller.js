
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["subject", "objective"]

  connect() {
    this.filter()
  }

  filter() {
    const selectedSubject = this.subjectTarget.value

    Array.from(this.objectiveTarget.options).forEach((option) => {
      // On conserve toujours l'option vide "Choisir un objectif"
      if (!option.value) return

      const objectiveSubject = option.dataset.subjectId

      const matches = selectedSubject === "" ||
                      objectiveSubject === selectedSubject

      option.hidden = !matches
      option.disabled = !matches
    })

    // Si l'objectif sélectionné ne correspond plus à la matière,
    // on réinitialise la sélection.
    const selectedOption = this.objectiveTarget.selectedOptions[0]

    if (selectedOption && selectedOption.disabled) {
      this.objectiveTarget.value = ""
    }
  }
}
