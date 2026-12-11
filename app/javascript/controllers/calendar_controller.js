
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["calendar", "date"]

  static values = {
    events: Array,
    newUrl: String
  }

  connect() {
    this.calendar = new FullCalendar.Calendar(this.calendarTarget, {
      initialView: "dayGridMonth",
      locale: "fr",
      height: "auto",

      initialDate: this.hasDateTarget && this.dateTarget.value
        ? this.dateTarget.value
        : new Date(),

      headerToolbar: {
        left: "prev,next today",
        center: "title",
        right: ""
      },

      events: this.eventsValue.map(event => ({
        ...event,
        allDay: true,
        backgroundColor: "#dcefe5",
        borderColor: "#789b87",
        textColor: "#514b45"
      })),

      dateClick: (info) => {
        // Si le calendrier est dans le formulaire
        if (this.hasDateTarget) {
          this.dateTarget.value = info.dateStr

          this.dateTarget.dispatchEvent(
            new Event("change", { bubbles: true })
          )

          this.calendar.gotoDate(info.dateStr)
          this.calendar.unselect()
        } else {
          // Si c'est le calendrier principal
          this.openModal(
            `${this.newUrlValue}?activity_date=${info.dateStr}`
          )
        }
      },

      eventClick: (info) => {
        info.jsEvent.preventDefault()
        this.openModal(info.event.url)
      }
    })

    this.calendar.render()
  }

  openModal(url) {
    const link = document.createElement("a")
    link.href = url
    link.dataset.turboFrame = "activity_modal"

    document.body.appendChild(link)
    link.click()
    link.remove()
  }

  disconnect() {
    this.calendar?.destroy()
  }

  refreshAfterDeletion() {
    window.location.reload()
  }
}


