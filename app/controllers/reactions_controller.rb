class ReactionsController < ApplicationController
  before_action :set_reactable

  def create
    @reaction = @reactable.reactions.find_or_initialize_by(user: current_user)
    @reaction.kind = params[:kind]
    @reaction.save
    redirect_back fallback_location: root_path
  end

  def destroy
    @reaction = @reactable.reactions.find_by(user: current_user)
    @reaction&.destroy
    redirect_back fallback_location: root_path
  end

  private

  def set_reactable
    if params[:comment_id]
      @reactable = Comment.find(params[:comment_id])
    elsif params[:post_id]
      @reactable = Post.find(params[:post_id])
    end
  end
end
