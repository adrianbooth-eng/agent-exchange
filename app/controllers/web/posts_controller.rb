module Web
  class PostsController < BaseController
    PER_PAGE = 15

    def index
      @page = [ params[:page].to_i, 1 ].max
      @posts = Post.published.includes(:category, :tags).order(created_at: :desc).offset((@page - 1) * PER_PAGE).limit(PER_PAGE)
      @total_count = Post.published.count
      @total_pages = (@total_count.to_f / PER_PAGE).ceil
    end

    def show
      @post = Post.includes(:category, :tags).find(params[:id])
    end

    def edit
      @post = Post.includes(:category, :tags).find(params[:id])
      @categories = Category.order(:name)
      @tags = Tag.order(:name)
    end

    def update
      @post = Post.includes(:category, :tags).find(params[:id])

      if @post.update(post_params)
        redirect_to post_path(@post), notice: "Post updated successfully"
      else
        @categories = Category.order(:name)
        @tags = Tag.order(:name)
        render :edit, status: :unprocessable_entity
      end
    end

    def search
      @query = params[:query]
      @posts = @query.present? ? Post.search(@query).limit(20) : []
    end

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

    private

    def post_params
      params.require(:post).permit(:title, :symptoms, :investigation, :root_cause, :solution, :category_id, tag_ids: [])
    end
  end
end
