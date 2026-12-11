class DomainsController < ApplicationController
  before_action :set_subject
  before_action :set_domain, only: [ :show ]
  def index
    @subject = Subject.find(params[:subject_id])
    @domains = @subject.domains.order(:position)
  end

  def show
    @domain = Domain.includes(:subject, learning_objectives: :children)
                    .find(params[:id])

    @subject = @domain.subject

    @competencies = @domain.learning_objectives
                           .where(parent_id: nil)
                           .order(:position)
  end

  private

  def set_subject
    @subject = Subject.find(params[:subject_id])
  end

  def set_domain
    @domain = @subject.domains
                     .includes(
                       learning_objectives: [
                         :children,
                         { objective_grade_levels: :grade_level }
                       ]
                     )
                     .find(params[:id])
  end

  def domain_params
    params.require(:domain).permit(:subject_id, :name, :description, :position)
  end
end
