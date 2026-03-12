import consumer from "channels/consumer"

function showToast(toast) {
  const container = document.getElementById("toast-container")
  if (!container) return

  // Don't show toast if already viewing that conversation
  const messages = document.getElementById("messages")
  if (messages && messages.dataset.conversationId === String(toast.conversation_id)) return

  const el = document.createElement("a")
  el.href = `/conversations/${toast.conversation_id}`
  el.setAttribute("data-turbo", "true")
  el.style.cssText = "pointer-events:auto; display:flex; align-items:center; gap:12px; background:#fff; border-radius:12px; box-shadow:0 8px 24px rgba(0,0,0,.12); border:1px solid #f3f4f6; padding:12px 16px; min-width:280px; max-width:360px; text-decoration:none; transform:translateX(120%); transition:transform .3s ease-out;"

  el.innerHTML = `
    <div style="width:36px;height:36px;border-radius:50%;background:#6366f1;display:flex;align-items:center;justify-content:center;color:#fff;font-size:14px;font-weight:700;flex-shrink:0;">
      ${toast.sender[0].toUpperCase()}
    </div>
    <div style="flex:1;min-width:0;">
      <p style="font-size:13px;font-weight:600;color:#111827;margin:0;">${toast.sender}</p>
      <p style="font-size:12px;color:#6b7280;margin:2px 0 0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${toast.body}</p>
    </div>
  `

  container.appendChild(el)

  // Animate in
  requestAnimationFrame(() => {
    requestAnimationFrame(() => {
      el.style.transform = "translateX(0)"
    })
  })

  // Auto dismiss after 4s
  setTimeout(() => {
    el.style.transform = "translateX(120%)"
    setTimeout(() => el.remove(), 300)
  }, 4000)
}

consumer.subscriptions.create("NotificationChannel", {
  received(data) {
    if (data.unread_count !== undefined) {
      const badge = document.getElementById("unread-badge")
      if (badge) {
        if (data.unread_count > 0) {
          badge.textContent = data.unread_count > 99 ? "99+" : data.unread_count
          badge.classList.remove("hidden")
        } else {
          badge.classList.add("hidden")
        }
      }
    }

    if (data.toast) {
      showToast(data.toast)
    }
  }
})
