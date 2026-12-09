
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["activity", "objective"]
  static values = { url: String }

  async loadObjectives() {
    const activityId = this.activityTarget.value

    this.objectiveTarget.replaceChildren(
      new Option("Chargement des objectifs...", "")
    )

    this.objectiveTarget.disabled = true

    if (!activityId) {
      this.resetObjectives()
      return
    }

    try {
      const url = new URL(this.urlValue, window.location.origin)
      url.searchParams.set("activity_id", activityId)

      const response = await fetch(url, {
        headers: { Accept: "application/json" }
      })

      if (!response.ok) {
        throw new Error("Impossible de charger les objectifs.")
      }

      const objectives = await response.json()

      this.resetObjectives()

      objectives.forEach(objective => {
        this.objectiveTarget.add(
          new Option(objective.title, objective.id)
        )
      })

      this.objectiveTarget.disabled = false
    } catch (error) {
      this.resetObjectives()
      console.error(error)
    }
  }

  resetObjectives() {
    this.objectiveTarget.replaceChildren(
      new Option("Choisir un objectif", "")
    )

    this.objectiveTarget.disabled = false
  }
}
