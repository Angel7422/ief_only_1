
class LearningObjectivesController < ApplicationController
  before_action :set_curriculum_version
  before_action :set_learning_objective, only: %i[show edit update destroy]

 def index
  @curriculum_version = CurriculumVersion.find(params[:curriculum_version_id])

  @learning_objectives = @curriculum_version.learning_objectives
    .where(parent_id: nil)
    .includes(
      :domain,
      :children,
      :objective_grade_levels,
      domain: :subject,
      children: [ :objective_grade_levels ]
    )
    .order(:position)
end

  def show
    @children = @learning_objective.children
      .includes(objective_grade_levels: :grade_level)
      .order(:position)

    @domain = @learning_objective.domain
    @subject = @domain.subject

    @grade_levels = @learning_objective.grade_levels
  end

  def new
    @learning_objective = @curriculum_version.learning_objectives.new
    set_form_collections
  end

  def create
    @learning_objective = @curriculum_version.learning_objectives.new(
      learning_objective_params
    )

    assign_parent

    if @learning_objective.save
      redirect_to curriculum_version_learning_objective_path(
        @curriculum_version,
        @learning_objective
      ), notice: "Objectif créé avec succès !"
    else
      set_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    set_form_collections
  end

  def update
    @learning_objective.assign_attributes(learning_objective_params)
    assign_parent

    if @learning_objective.save
      redirect_to curriculum_version_learning_objective_path(
        @curriculum_version,
        @learning_objective
      ), notice: "Objectif modifié avec succès."
    else
      set_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @learning_objective.destroy

    redirect_to curriculum_version_learning_objectives_path(
      @curriculum_version
    ), notice: "Objectif supprimé avec succès."
  end

  private

  def set_curriculum_version
    @curriculum_version = CurriculumVersion.find(
      params[:curriculum_version_id]
    )
  end

  def set_learning_objective
    @learning_objective = @curriculum_version.learning_objectives.find(
      params[:id]
    )
  end

  def set_form_collections
    @domains = Domain.includes(:subject).order(:name)

    @parents = @curriculum_version.learning_objectives
      .where.not(id: @learning_objective.id)
      .order(:title)
  end

  def assign_parent
    parent_id = params.dig(:learning_objective, :parent_id)

    if parent_id.blank?
      @learning_objective.parent = nil
    else
      @learning_objective.parent =
        @curriculum_version.learning_objectives.find(parent_id)
    end
  end

  def learning_objective_params
    params.require(:learning_objective).permit(
      :domain_id,
      :code,
      :title,
      :description,
      :objective_type,
      :position
    )
  end
end
