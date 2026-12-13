class LearningProgressesController < ApplicationController
  before_action :set_child
  before_action :set_learning_progress, only: %i[show edit update destroy]
  before_action :set_form_collections, only: %i[edit update]


  def index
    @learning_progresses = @child.learning_progresses
      .includes(:learning_objective, :school_year)
      .order(observed_on: :desc)
  end

  def objectives
    selected_year = @child.school_years.find(params[:school_year_id])

    enrollment = @child.child_school_years
      .includes(:grade_level)
      .find_by!(school_year: selected_year)

    current_level = enrollment.grade_level

    previous_objective_ids = @child.learning_progresses
      .joins(:school_year)
      .where("school_years.start_date < ?", selected_year.start_date)
      .where.not(status: "acquired")
      .select(:learning_objective_id)
      .distinct

    current_objective_ids = LearningObjective
      .joins(:grade_levels)
      .where(grade_levels: { id: current_level.id })
      .select(:id)

    @learning_objectives = LearningObjective
      .where(id: current_objective_ids)
      .or(LearningObjective.where(id: previous_objective_ids))
      .includes(domain: :subject)
      .distinct
      .order(:title)

    render partial: "objective_options",
       locals: { learning_objectives: @learning_objectives }
  end

  def show
  end

  def new
    @learning_progress = @child.learning_progresses.new
    # @learning_progress.school_year = SchoolYear.current
    enrollment = @child.child_school_years
      .includes(:school_year)
      .joins(:school_year)
      .order("school_years.start_date DESC")
      .first

    @learning_progress.school_year = enrollment&.school_year

    set_form_collections
  end

  def create
    @learning_progress = @child.learning_progresses.new(learning_progress_params)

    unless @child.school_years.exists?(
      id: @learning_progress.school_year_id
    )
      @learning_progress.errors.add(
        :school_year,
        "n'est pas associée à cet enfant"
      )
      set_form_collections
      render :new, status: :unprocessable_entity
      return
    end

    if @learning_progress.save
      redirect_to child_learning_progress_path(@child, @learning_progress),
                  notice: "Suivi pédagogique créé avec succès."
    else
      set_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @learning_progress.update(learning_progress_params)
      redirect_to child_learning_progress_path(@child, @learning_progress),
                  notice: "Suivi pédagogique modifié avec succès."
    else
      set_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @learning_progress.destroy

    redirect_to child_learning_progresses_path(@child),
                notice: "Suivi pédagogique supprimé avec succès."
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def set_learning_progress
    @learning_progress = @child.learning_progresses.find(params[:id])
  end

def set_form_collections
  @subjects = Subject.order(:position)
  @school_years = @child.school_years.order(start_date: :desc)

  selected_year = @learning_progress&.school_year

  selected_year ||= @child.child_school_years
    .includes(:school_year)
    .joins(:school_year)
    .order("school_years.start_date DESC")
    .first&.school_year

    return @learning_objectives = LearningObjective.none unless selected_year

  enrollment = @child.child_school_years
    .includes(:grade_level)
    .find_by(school_year: selected_year)

  return @learning_objectives = LearningObjective.none unless enrollment

  current_level = enrollment.grade_level

  previous_objective_ids = @child.learning_progresses
    .joins(:school_year)
    .where("school_years.start_date < ?", selected_year.start_date)
    .where.not(status: "acquired")
    .select(:learning_objective_id)
    .distinct

  current_objective_ids = LearningObjective
    .joins(:grade_levels)
    .where(grade_levels: { id: current_level.id })
    .select(:id)

  @learning_objectives = LearningObjective
    .where(id: current_objective_ids)
    .or(LearningObjective.where(id: previous_objective_ids))
    .includes(domain: :subject)
    .distinct
    .order(:title)
end

  def learning_progress_params
    params.require(:learning_progress).permit(
      :learning_objective_id,
      :school_year_id,
      :status,
      :observed_on,
      :comment
    )
  end
end
