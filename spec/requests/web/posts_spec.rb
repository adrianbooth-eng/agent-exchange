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
