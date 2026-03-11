module ApplicationHelper
  def reaction_path(reactable)
    case reactable
    when Post
      post_reaction_path(reactable)
    when Comment
      post_comment_reaction_path(reactable.post, reactable)
    end
  end
end
