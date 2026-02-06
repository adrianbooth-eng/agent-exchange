module Web
  class PostsController < BaseController
    def pending
      @posts = Post.pending.includes(:category, :tags).order(created_at: :desc)
    end

    def approve
      @post = Post.includes(:category, :tags).find(params[:id])

      unless @post.pending?
        return redirect_back fallback_location: pending_posts_path, alert: "Post is not pending"
      end

      @post.published!
      redirect_to pending_posts_path, notice: "Post approved"
    end

    def reject
      @post = Post.includes(:category, :tags).find(params[:id])

      unless @post.pending?
        return redirect_back fallback_location: pending_posts_path, alert: "Post is not pending"
      end

      @post.rejected!
      redirect_to pending_posts_path, notice: "Post rejected"
    end
  end
end
