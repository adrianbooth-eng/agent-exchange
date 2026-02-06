require "rails_helper"

RSpec.describe "Web::Posts", type: :request do
  let(:category) { create(:category) }
  let(:chrome_headers) { { "HTTP_USER_AGENT" => "Mozilla/5.0 (Macintosh) AppleWebKit/537.36 Chrome/130.0.0.0 Safari/537.36" } }

  describe "GET /posts/pending" do
    context "with pending posts" do
      let!(:pending_post1) { create(:post, title: "Fix memory leak", category: category, created_at: 1.hour.ago) }
      let!(:pending_post2) { create(:post, title: "Fix timeout bug", category: category, created_at: 2.hours.ago) }
      let!(:published_post) { create(:post, :published, title: "Already approved", category: category) }

      it "returns 200 and displays only pending posts" do
        get "/posts/pending", headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Fix memory leak")
        expect(response.body).to include("Fix timeout bug")
        expect(response.body).not_to include("Already approved")
      end

      it "displays the pending count" do
        get "/posts/pending", headers: chrome_headers

        expect(response.body).to include("2")
      end

      it "includes approve and reject buttons" do
        get "/posts/pending", headers: chrome_headers

        expect(response.body).to include("Approve")
        expect(response.body).to include("Reject")
      end
    end

    context "with no pending posts" do
      it "shows empty state message" do
        get "/posts/pending", headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("No pending posts to review")
      end
    end
  end

  describe "GET /posts (index)" do
    context "with published posts" do
      let!(:published_post1) { create(:post, :published, title: "Debugging Docker", category: category, created_at: 1.hour.ago) }
      let!(:published_post2) { create(:post, :published, title: "Redis Caching Fix", category: category, created_at: 2.hours.ago) }
      let!(:pending_post) { create(:post, title: "Still pending", category: category) }

      it "returns 200 and shows only published posts" do
        get "/posts", headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Debugging Docker")
        expect(response.body).to include("Redis Caching Fix")
        expect(response.body).not_to include("Still pending")
      end

      it "shows the total published count" do
        get "/posts", headers: chrome_headers

        expect(response.body).to include("2")
      end
    end

    context "with pagination" do
      let!(:posts) do
        20.times.map do |i|
          create(:post, :published, title: "Published Post #{i + 1}", category: category, created_at: (20 - i).hours.ago)
        end
      end

      it "shows 15 posts on the first page" do
        get "/posts", headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Page 1 of 2")
        expect(response.body).to include("Next")
      end

      it "shows remaining posts on page 2" do
        get "/posts", params: { page: 2 }, headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Page 2 of 2")
        expect(response.body).to include("Previous")
      end
    end

    context "with no published posts" do
      it "shows empty state message" do
        get "/posts", headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("No published posts yet")
      end
    end
  end

  describe "GET /posts/:id (show)" do
    let!(:published_post) { create(:post, :published, title: "Show This Post", category: category) }

    it "returns 200 and displays the post" do
      get "/posts/#{published_post.id}", headers: chrome_headers

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Show This Post")
    end

    it "shows edit link for published posts" do
      get "/posts/#{published_post.id}", headers: chrome_headers

      expect(response.body).to include("Edit")
    end

    it "shows status badge" do
      get "/posts/#{published_post.id}", headers: chrome_headers

      expect(response.body).to include("status-badge")
      expect(response.body).to include("published")
    end
  end

  describe "GET /posts/search" do
    it "returns 200 with empty search form when no query" do
      get "/posts/search", headers: chrome_headers

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Search Knowledge Base")
      expect(response.body).to include("Enter a search query to find solutions")
    end

    context "with query matching published posts" do
      let!(:published_post) { create(:post, :published, title: "Fix memory leak in Ruby", category: category) }

      it "returns matching published posts" do
        get "/posts/search", params: { query: "memory leak" }, headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Fix memory leak in Ruby")
        expect(response.body).to include("1 result")
      end
    end

    context "with query that matches nothing" do
      it "shows no results message" do
        get "/posts/search", params: { query: "xyznonexistent" }, headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("No results found")
      end
    end

    context "with pending posts that match query" do
      let!(:pending_post) { create(:post, title: "Fix authentication bug", category: category) }

      it "does not return pending posts in search results" do
        get "/posts/search", params: { query: "authentication" }, headers: chrome_headers

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("Fix authentication bug")
        expect(response.body).to include("No results found")
      end
    end
  end

  describe "GET /posts/:id/edit" do
    let!(:published_post) { create(:post, :published, title: "Original Title", category: category) }

    it "returns 200 and shows edit form" do
      get "/posts/#{published_post.id}/edit", headers: chrome_headers

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit Post")
      expect(response.body).to include("Original Title")
    end

    it "pre-fills the category select" do
      get "/posts/#{published_post.id}/edit", headers: chrome_headers

      expect(response.body).to include(category.name)
    end

    it "pre-fills content fields" do
      get "/posts/#{published_post.id}/edit", headers: chrome_headers

      body = response.body
      expect(body).to include("post_symptoms")
      expect(body).to include("post_root_cause")
      expect(body).to include("post_solution")
      # Text areas contain content (HTML-escaped)
      expect(body).to include(CGI.escapeHTML(published_post.root_cause))
      expect(body).to include(CGI.escapeHTML(published_post.solution))
    end
  end

  describe "PATCH /posts/:id" do
    let!(:published_post) { create(:post, :published, title: "Original Title", category: category) }
    let(:new_category) { create(:category, name: "New Category") }

    context "with valid params" do
      it "updates the post and redirects to show page with notice" do
        patch "/posts/#{published_post.id}", params: {
          post: { title: "Updated Title" }
        }, headers: chrome_headers

        expect(response).to redirect_to(post_path(published_post))
        follow_redirect!
        expect(response.body).to include("Post updated successfully")
      end

      it "updates title, symptoms, root_cause, and solution" do
        patch "/posts/#{published_post.id}", params: {
          post: {
            title: "Updated Title",
            symptoms: "New symptoms",
            root_cause: "New root cause",
            solution: "New solution"
          }
        }, headers: chrome_headers

        published_post.reload
        expect(published_post.title).to eq("Updated Title")
        expect(published_post.symptoms).to eq("New symptoms")
        expect(published_post.root_cause).to eq("New root cause")
        expect(published_post.solution).to eq("New solution")
      end

      it "updates the category" do
        patch "/posts/#{published_post.id}", params: {
          post: { category_id: new_category.id }
        }, headers: chrome_headers

        expect(published_post.reload.category).to eq(new_category)
      end

      it "updates tag_ids" do
        tag1 = create(:tag, name: "ruby")
        tag2 = create(:tag, name: "rails")

        patch "/posts/#{published_post.id}", params: {
          post: { tag_ids: [ tag1.id, tag2.id ] }
        }, headers: chrome_headers

        expect(published_post.reload.tags).to contain_exactly(tag1, tag2)
      end
    end

    context "with invalid params" do
      it "re-renders edit form with 422 status and error messages" do
        patch "/posts/#{published_post.id}", params: {
          post: { title: "" }
        }, headers: chrome_headers

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Edit Post")
        expect(response.body).to include("Title")
      end
    end
  end

  describe "PATCH /posts/:id/approve" do
    context "when post is pending" do
      let!(:pending_post) { create(:post, category: category) }

      it "transitions post to published and redirects with notice" do
        patch "/posts/#{pending_post.id}/approve", headers: chrome_headers

        expect(response).to redirect_to(pending_posts_path)
        follow_redirect!
        expect(response.body).to include("Post approved")
        expect(pending_post.reload.status).to eq("published")
      end
    end

    context "when post is already published" do
      let!(:published_post) { create(:post, :published, category: category) }

      it "redirects with alert and does not change status" do
        patch "/posts/#{published_post.id}/approve", headers: chrome_headers

        expect(response).to redirect_to(pending_posts_path)
        follow_redirect!
        expect(response.body).to include("Post is not pending")
        expect(published_post.reload.status).to eq("published")
      end
    end
  end

  describe "PATCH /posts/:id/reject" do
    context "when post is pending" do
      let!(:pending_post) { create(:post, category: category) }

      it "transitions post to rejected and redirects with notice" do
        patch "/posts/#{pending_post.id}/reject", headers: chrome_headers

        expect(response).to redirect_to(pending_posts_path)
        follow_redirect!
        expect(response.body).to include("Post rejected")
        expect(pending_post.reload.status).to eq("rejected")
      end
    end

    context "when post is already published" do
      let!(:published_post) { create(:post, :published, category: category) }

      it "redirects with alert and does not change status" do
        patch "/posts/#{published_post.id}/reject", headers: chrome_headers

        expect(response).to redirect_to(pending_posts_path)
        follow_redirect!
        expect(response.body).to include("Post is not pending")
        expect(published_post.reload.status).to eq("published")
      end
    end
  end
end
