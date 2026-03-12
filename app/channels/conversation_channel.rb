class ConversationChannel < ApplicationCable::Channel
  def subscribed
    @conversation = Conversation.find(params[:conversation_id])
    if @conversation.users.include?(current_user)
      stream_for "#{@conversation.id}_#{current_user.id}"
    else
      reject
    end
  end

  def unsubscribed
    stop_all_streams
  end

  def mark_read
    unread = @conversation.messages.where.not(sender: current_user).where(read_at: nil)
    message_ids = unread.pluck(:id)
    return if message_ids.empty?

    unread.update_all(read_at: Time.current)

    message_ids.each do |mid|
      @conversation.users.each do |user|
        ConversationChannel.broadcast_to("#{@conversation.id}_#{user.id}", read: mid)
      end
    end

    # Update unread badge for current user
    unread_count = Message.where.not(sender: current_user)
                          .where(conversation_id: current_user.conversation_ids, read_at: nil).count
    NotificationChannel.broadcast_to(current_user.id, unread_count: unread_count)
  end
end
