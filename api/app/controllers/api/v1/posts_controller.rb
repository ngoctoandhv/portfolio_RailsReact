module Api
  module V1
    class PostsController < ApplicationController
      skip_before_action :verify_authenticity_token

      def index
        posts = Post.published.recent
        render json: posts.map { |p| post_json(p) }
      end

      def show
        post = Post.published.find_by!(slug: params[:id])
        render json: post_json(post)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Post not found" }, status: :not_found
      end

      private

      def post_json(post)
        {
          id: post.id,
          title: post.title,
          content: post.content,
          slug: post.slug,
          published_at: post.published_at,
          author: post.user&.name || post.user&.email,
          created_at: post.created_at,
          updated_at: post.updated_at
        }
      end
    end
  end
end
