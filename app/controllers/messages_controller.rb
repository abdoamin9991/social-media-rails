class MessagesController < ApplicationController
  def create
    @conversation = current_user.conversations.find(params[:conversation_id])
    @message = @conversation.messages.build(message_params.merge(sender: current_user))

    if @message.save
      @conversation.touch
      @conversation.users.each do |user|
        ConversationChannel.broadcast_to(
          "#{@conversation.id}_#{user.id}",
          message: render_message(@message, user)
        )
      end

      # Broadcast unread count + toast to recipients
      @conversation.users.where.not(id: current_user.id).each do |recipient|
        unread = Message.where.not(sender: recipient)
                        .where(conversation_id: recipient.conversation_ids, read_at: nil).count
        NotificationChannel.broadcast_to(recipient.id,
          unread_count: unread,
          toast: {
            sender: current_user.username,
            body: @message.body.present? ? @message.body.truncate(50) : "Sent an image",
            conversation_id: @conversation.id
          }
        )
      end

      head :ok
    else
      head :unprocessable_entity
    end
  end

  private

  def message_params
    params.require(:message).permit(:body, :image)
  end

  def render_message(message, recipient)
    render_to_string(
      partial: "messages/message",
      locals: { message: message, current_user: recipient }
    )
  end
end
