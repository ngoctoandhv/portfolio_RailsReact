module Api
  module V1
    class ProjectsController < ApplicationController
      skip_before_action :verify_authenticity_token

      def index
        projects = Project.ordered.all
        render json: projects.map { |p| project_json(p) }
      end

      def show
        project = Project.find_by!(slug: params[:id])
        render json: project_json(project)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Project not found" }, status: :not_found
      end

      private

      def project_json(project)
        {
          id: project.id,
          name: project.name,
          description: project.description,
          url: project.url,
          tech_stack: project.tech_stack,
          position: project.position,
          is_featured: project.is_featured,
          slug: project.slug,
          thumbnail_url: project.thumbnail.attached? ? url_for(project.thumbnail) : nil,
          created_at: project.created_at,
          updated_at: project.updated_at
        }
      end
    end
  end
end
