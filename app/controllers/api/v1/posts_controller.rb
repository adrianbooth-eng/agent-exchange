module Api
  module V1
    class PostsController < BaseController
      VALID_STATUSES = %w[pending published rejected].freeze

      def index
        if params[:status].present?
          unless VALID_STATUSES.include?(params[:status])
            return render json: { error: "Invalid status. Must be one of: pending, published, rejected" },
                          status: :bad_request
          end

          @posts = Post.where(status: params[:status])
        else
          @posts = Post.all
        end

        @posts = @posts.includes(:category, :tags).order(created_at: :desc)

        render json: { posts: @posts.map { |p| post_json(p) } }
      end

      def create
        @post = Post.new(post_params)

        if @post.save
          render json: { post: post_json(@post) }, status: :created
        else
          render_errors(@post)
        end
      end

      private

      def post_params
        params.require(:post).permit(:title, :symptoms, :investigation, :root_cause, :solution, :category_id, tag_ids: [])
      end

      def post_json(post)
        {
          id: post.id,
          title: post.title,
          symptoms: post.symptoms,
          investigation: post.investigation,
          root_cause: post.root_cause,
          solution: post.solution,
          status: post.status,
          category: { id: post.category.id, name: post.category.name },
          tags: post.tags.map { |t| { id: t.id, name: t.name } },
          created_at: post.created_at,
          updated_at: post.updated_at
        }
      end
    end
  end
end
