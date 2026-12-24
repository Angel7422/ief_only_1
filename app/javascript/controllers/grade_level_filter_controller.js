import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  // Éléments HTML utilisés par le contrôleur
  static targets = ["cycle", "gradeLevel"]

  // Filtrer les niveaux lorsque le cycle change
  filter() {
    // Récupérer le code du cycle sélectionné
    const cycle = this.cycleTarget.value

    // Parcourir les options du niveau scolaire
    Array.from(this.gradeLevelTarget.options).forEach(option => {

      // Lire le cycle associé à chaque option
      const optionCycle = option.dataset.cycle

      // Afficher uniquement les niveaux du cycle sélectionné
      option.hidden = optionCycle !== cycle && option.value !== ""
    })

    // Réinitialiser le niveau sélectionné
    this.gradeLevelTarget.value = ""
  }
}
