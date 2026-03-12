class ConversationsController < ApplicationController
  def index
    @conversations = current_user.conversations
                                 .includes(:users, messages: :sender)
                                 .order(updated_at: :desc)
  end

  def show
    @conversation = current_user.conversations.find(params[:id])
    @messages = @conversation.messages.includes(:sender).order(:created_at)
    @message = Message.new
    mark_as_read
  end

  def create
    if params[:group_id].present?
      group = current_user.groups.find(params[:group_id])
      @conversation = group.conversation || group.create_conversation!
      group.approved_members.each do |member|
        @conversation.conversation_participants.find_or_create_by!(user: member)
      end
    else
      recipient = User.find(params[:recipient_id])
      @conversation = find_or_create_direct_conversation(recipient)
    end

    redirect_to @conversation
  end

  private

  def mark_as_read
    unread = @conversation.messages.where.not(sender: current_user).where(read_at: nil)
    message_ids = unread.pluck(:id)
    return if message_ids.empty?

    unread.update_all(read_at: Time.current)

    # Notify senders their messages were read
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

  def find_or_create_direct_conversation(recipient)
    shared = current_user.conversations.direct.select do |c|
      c.users.include?(recipient)
    end.first

    return shared if shared

    conversation = Conversation.create!
    conversation.conversation_participants.create!(user: current_user)
    conversation.conversation_participants.create!(user: recipient)
    conversation
  end
end
