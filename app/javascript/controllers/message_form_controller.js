import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "fileInput", "preview", "previewImage"]

  submit(event) {
    if (!event.shiftKey) {
      event.preventDefault()
      this.element.requestSubmit()
    }
  }

  previewFile() {
    const file = this.fileInputTarget.files[0]
    if (!file) return

    const reader = new FileReader()
    reader.onload = (e) => {
      this.previewImageTarget.src = e.target.result
      this.previewTarget.classList.remove("hidden")
    }
    reader.readAsDataURL(file)
  }

  removeImage() {
    this.fileInputTarget.value = ""
    this.previewTarget.classList.add("hidden")
    this.previewImageTarget.src = ""
  }

  connect() {
    this.element.addEventListener("turbo:submit-end", (event) => {
      if (event.detail.success) {
        this.inputTarget.value = ""
        this.removeImage()
      }
    })
  }
}
