import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["etape", "champ"]

  connect() {
    this.toggle()
  }

  toggle() {
    this.champTarget.hidden = this.etapeTarget.value !== "Perdue"
  }
}