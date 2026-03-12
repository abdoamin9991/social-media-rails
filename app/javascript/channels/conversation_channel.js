import consumer from "channels/consumer"

let subscription = null

function subscribeToConversation() {
  // Clean up previous subscription
  if (subscription) {
    subscription.unsubscribe()
    subscription = null
  }

  const chatContainer = document.getElementById("messages")
  const conversationId = chatContainer?.dataset?.conversationId
  if (!chatContainer || !conversationId) return

  subscription = consumer.subscriptions.create(
    { channel: "ConversationChannel", conversation_id: conversationId },
    {
      connected() {
        console.log("Connected to conversation", conversationId)
        // Mark existing unread messages as read on connect
        this.perform("mark_read")
      },

      disconnected() {
        console.log("Disconnected from conversation", conversationId)
      },

      received(data) {
        if (data.message) {
          const messageList = chatContainer.querySelector("[data-messages-list]") || chatContainer
          messageList.insertAdjacentHTML("beforeend", data.message)
          chatContainer.scrollTop = chatContainer.scrollHeight

          // If message is from someone else, mark as read immediately
          const lastMsg = messageList.lastElementChild
          if (lastMsg && lastMsg.classList.contains("justify-start")) {
            this.perform("mark_read")
          }
        }

        if (data.read) {
          const meta = chatContainer.querySelector(`[data-message-id="${data.read}"]`)
          if (meta) {
            const svg = meta.querySelector("svg")
            if (svg) {
              svg.setAttribute("class", "w-4 h-3 flex-shrink-0 text-indigo-200/70")
              svg.setAttribute("viewBox", "0 0 24 24")
              svg.innerHTML = '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M1 13l4 4L15 7M8 13l4 4L22 7"></path>'
            }
          }
        }
      }
    }
  )
}

// Works with Turbo navigation
document.addEventListener("turbo:load", subscribeToConversation)
