require "rails_helper"

RSpec.describe "Api::V1::Posts", type: :request do
  let(:headers) { { "Content-Type" => "application/json", "Accept" => "application/json" } }

  describe "POST /api/v1/posts" do
    let(:category) { create(:category) }

    context "with valid params" do
      let(:valid_params) do
        {
          post: {
            title: "Fix N+1 query in dashboard",
            symptoms: "Dashboard page loads slowly",
            investigation: "Checked query logs, found N+1",
            root_cause: "Missing eager loading",
            solution: "Added includes(:category, :tags)",
            category_id: category.id
          }
        }
      end

      it "returns 201 status" do
        post "/api/v1/posts", params: valid_params.to_json, headers: headers
        expect(response).to have_http_status(:created)
      end

      it "creates a post with pending status" do
        post "/api/v1/posts", params: valid_params.to_json, headers: headers
        json = JSON.parse(response.body)

        expect(json["post"]["status"]).to eq("pending")
        expect(json["post"]["title"]).to eq("Fix N+1 query in dashboard")
      end

      it "persists the post in the database" do
        expect {
          post "/api/v1/posts", params: valid_params.to_json, headers: headers
        }.to change(Post, :count).by(1)
      end

      it "includes nested category in response" do
        post "/api/v1/posts", params: valid_params.to_json, headers: headers
        json = JSON.parse(response.body)

        expect(json["post"]["category"]["id"]).to eq(category.id)
        expect(json["post"]["category"]["name"]).to eq(category.name)
      end
    end

    context "with tag_ids" do
      let(:tag1) { create(:tag) }
      let(:tag2) { create(:tag) }
      let(:params_with_tags) do
        {
          post: {
            title: "Post with tags",
            category_id: category.id,
            tag_ids: [ tag1.id, tag2.id ]
          }
        }
      end

      it "returns 201 and associates tags" do
        post "/api/v1/posts", params: params_with_tags.to_json, headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:created)
        expect(json["post"]["tags"].length).to eq(2)
        tag_names = json["post"]["tags"].map { |t| t["name"] }
        expect(tag_names).to contain_exactly(tag1.name, tag2.name)
      end
    end

    context "with missing title" do
      let(:invalid_params) do
        {
          post: {
            title: "",
            category_id: category.id
          }
        }
      end

      it "returns 422 with errors" do
        post "/api/v1/posts", params: invalid_params.to_json, headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]).to include("Title can't be blank")
      end
    end

    context "with missing category_id" do
      let(:invalid_params) do
        {
          post: {
            title: "Missing category"
          }
        }
      end

      it "returns 422 with errors" do
        post "/api/v1/posts", params: invalid_params.to_json, headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]).to be_present
      end
    end

    context "when attempting to set status" do
      let(:params_with_status) do
        {
          post: {
            title: "Trying to set status",
            category_id: category.id,
            status: "published"
          }
        }
      end

      it "ignores the status param and defaults to pending" do
        post "/api/v1/posts", params: params_with_status.to_json, headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:created)
        expect(json["post"]["status"]).to eq("pending")
      end
    end
  end

  describe "GET /api/v1/posts" do
    let(:category) { create(:category) }

    context "without filters" do
      let!(:post1) { create(:post, category: category, created_at: 1.day.ago) }
      let!(:post2) { create(:post, category: category, created_at: Time.current) }

      it "returns all posts" do
        get "/api/v1/posts", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:ok)
        expect(json["posts"].length).to eq(2)
      end

      it "orders posts by created_at desc (newest first)" do
        get "/api/v1/posts", headers: headers
        json = JSON.parse(response.body)

        expect(json["posts"].first["id"]).to eq(post2.id)
        expect(json["posts"].last["id"]).to eq(post1.id)
      end
    end

    context "with status=pending filter" do
      let!(:pending_post) { create(:post, category: category) }
      let!(:published_post) { create(:post, :published, category: category) }

      it "returns only pending posts" do
        get "/api/v1/posts", params: { status: "pending" }, headers: headers
        json = JSON.parse(response.body)

        expect(json["posts"].length).to eq(1)
        expect(json["posts"].first["status"]).to eq("pending")
      end
    end

    context "with status=published filter" do
      let!(:pending_post) { create(:post, category: category) }
      let!(:published_post) { create(:post, :published, category: category) }

      it "returns only published posts" do
        get "/api/v1/posts", params: { status: "published" }, headers: headers
        json = JSON.parse(response.body)

        expect(json["posts"].length).to eq(1)
        expect(json["posts"].first["status"]).to eq("published")
      end
    end

    context "with invalid status" do
      it "returns 400 with error message" do
        get "/api/v1/posts", params: { status: "invalid" }, headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:bad_request)
        expect(json["error"]).to eq("Invalid status. Must be one of: pending, published, rejected")
      end
    end

    context "with nested associations" do
      let(:tag1) { create(:tag) }
      let(:tag2) { create(:tag) }
      let!(:post_with_tags) { create(:post, category: category, tags: [ tag1, tag2 ]) }

      it "includes nested category and tags" do
        get "/api/v1/posts", headers: headers
        json = JSON.parse(response.body)
        post_data = json["posts"].first

        expect(post_data["category"]["id"]).to eq(category.id)
        expect(post_data["category"]["name"]).to eq(category.name)
        expect(post_data["tags"].length).to eq(2)
        tag_names = post_data["tags"].map { |t| t["name"] }
        expect(tag_names).to contain_exactly(tag1.name, tag2.name)
      end
    end
  end

  describe "PATCH /api/v1/posts/:id/approve" do
    let(:category) { create(:category) }

    context "when post is pending" do
      let!(:pending_post) { create(:post, category: category) }
      let(:tag1) { create(:tag) }
      let(:tag2) { create(:tag) }

      it "returns 200 and transitions to published" do
        patch "/api/v1/posts/#{pending_post.id}/approve", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:ok)
        expect(json["post"]["status"]).to eq("published")
      end

      it "persists the status change in the database" do
        patch "/api/v1/posts/#{pending_post.id}/approve", headers: headers

        expect(pending_post.reload.status).to eq("published")
      end

      it "includes full post serialization with category and tags" do
        pending_post.tags << [ tag1, tag2 ]

        patch "/api/v1/posts/#{pending_post.id}/approve", headers: headers
        json = JSON.parse(response.body)

        expect(json["post"]["category"]["id"]).to eq(category.id)
        expect(json["post"]["category"]["name"]).to eq(category.name)
        expect(json["post"]["tags"].length).to eq(2)
        tag_names = json["post"]["tags"].map { |t| t["name"] }
        expect(tag_names).to contain_exactly(tag1.name, tag2.name)
      end
    end

    context "when post is already published" do
      let!(:published_post) { create(:post, :published, category: category) }

      it "returns 422 with error message" do
        patch "/api/v1/posts/#{published_post.id}/approve", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["error"]).to include("not pending")
      end
    end

    context "when post is already rejected" do
      let!(:rejected_post) { create(:post, :rejected, category: category) }

      it "returns 422 with error message" do
        patch "/api/v1/posts/#{rejected_post.id}/approve", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["error"]).to include("not pending")
      end
    end

    context "when post does not exist" do
      it "returns 404 with error message" do
        patch "/api/v1/posts/999999/approve", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:not_found)
        expect(json["error"]).to eq("Record not found")
      end
    end
  end

  describe "PATCH /api/v1/posts/:id/reject" do
    let(:category) { create(:category) }

    context "when post is pending" do
      let!(:pending_post) { create(:post, category: category) }

      it "returns 200 and transitions to rejected" do
        patch "/api/v1/posts/#{pending_post.id}/reject", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:ok)
        expect(json["post"]["status"]).to eq("rejected")
      end

      it "persists the status change in the database" do
        patch "/api/v1/posts/#{pending_post.id}/reject", headers: headers

        expect(pending_post.reload.status).to eq("rejected")
      end

      it "includes full post serialization with category" do
        patch "/api/v1/posts/#{pending_post.id}/reject", headers: headers
        json = JSON.parse(response.body)

        expect(json["post"]["category"]["id"]).to eq(category.id)
        expect(json["post"]["title"]).to eq(pending_post.title)
      end
    end

    context "when post is already published" do
      let!(:published_post) { create(:post, :published, category: category) }

      it "returns 422 with error message" do
        patch "/api/v1/posts/#{published_post.id}/reject", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["error"]).to include("not pending")
      end
    end

    context "when post does not exist" do
      it "returns 404 with error message" do
        patch "/api/v1/posts/999999/reject", headers: headers
        json = JSON.parse(response.body)

        expect(response).to have_http_status(:not_found)
        expect(json["error"]).to eq("Record not found")
      end
    end
  end
end
