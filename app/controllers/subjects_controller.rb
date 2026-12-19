class SubjectsController < ApplicationController
  def index
    @subjects = Subject.includes(:domains).order(:position, :name)
  end

def show
  @subject = Subject.find(params[:id])
  @domains = @subject.domains.order(:position)

  @learning_objectives = LearningObjective
    .joins(:domain)
    .where(domains: { subject_id: @subject.id })
    .includes(:domain, :curriculum_version, :objective_grade_levels)
    .order(:position)
end

  private

  def subject_params
    params.require(:subject).permit(:name, :description, :position)
  end
end
