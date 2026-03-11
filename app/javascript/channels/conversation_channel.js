import consumer from "channels/consumer"

const chatContainer = document.getElementById("messages")
const conversationId = chatContainer?.dataset?.conversationId

if (chatContainer && conversationId) {
  consumer.subscriptions.create(
    { channel: "ConversationChannel", conversation_id: conversationId },
    {
      connected() {
        console.log("Connected to conversation", conversationId)
      },

      disconnected() {
        console.log("Disconnected from conversation", conversationId)
      },

      received(data) {
        chatContainer.insertAdjacentHTML("beforeend", data.message)
        chatContainer.scrollTop = chatContainer.scrollHeight
      }
    }
  )
}
