import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["note", "button"]

  toggle() {
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition
    if (!SpeechRecognition) { alert("Dictée non supportée par ce navigateur"); return }

    if (this.recognition) { this.recognition.stop(); return }

    this.recognition = new SpeechRecognition()
    this.recognition.lang = "fr-FR"
    this.recognition.continuous = true
    this.recognition.interimResults = false
    this.recognition.onresult = (event) => {
      for (let i = event.resultIndex; i < event.results.length; i++) {
        if (event.results[i].isFinal) this.noteTarget.value += event.results[i][0].transcript + " "
      }
    }
    this.recognition.onend = () => { this.recognition = null; this.buttonTarget.textContent = "Dicter" }
    this.recognition.start()
    this.buttonTarget.textContent = "Stop"
  }
}