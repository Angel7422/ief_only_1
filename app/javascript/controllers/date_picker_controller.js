
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["calendar", "date"]

  connect() {
    this.selectedDate = this.dateTarget.value
    this.calendarVisible = false

    // Cacher le calendrier au chargement
    this.calendarTarget.hidden = true

    // Ouvrir le calendrier au clic sur le champ
    this.openCalendar = () => this.showCalendar()

    this.dateTarget.addEventListener("click", this.openCalendar)
  }

  showCalendar() {
    if (this.calendarVisible) return

    this.calendarTarget.hidden = false
    this.calendarVisible = true

    if (!this.calendar) {
      this.calendar = new FullCalendar.Calendar(this.calendarTarget, {
        initialView: "dayGridMonth",
        locale: "fr",
        height: "auto",

        initialDate: this.selectedDate || new Date(),

        headerToolbar: {
          left: "prev,next today",
          center: "title",
          right: ""
        },

        dateClick: (info) => {
          this.selectedDate = info.dateStr

          // Mettre à jour le champ date
          this.dateTarget.value = info.dateStr

          // Signaler le changement
          this.dateTarget.dispatchEvent(
            new Event("input", { bubbles: true })
          )

          this.dateTarget.dispatchEvent(
            new Event("change", { bubbles: true })
          )

          // Actualiser le calendrier
          this.calendar.gotoDate(info.dateStr)
          this.calendar.render()
        },

        dayCellClassNames: (info) => {
          const date = info.date.toLocaleDateString("en-CA")
          return date === this.selectedDate ? ["selected-date"] : []
        }
      })
    }

    this.calendar.render()
  }

  disconnect() {
    this.dateTarget.removeEventListener("click", this.openCalendar)
    this.calendar?.destroy()
  }
}
