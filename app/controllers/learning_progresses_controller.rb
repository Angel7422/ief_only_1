class LearningProgressesController < ApplicationController
  before_action :set_child
  before_action :set_learning_progress, only: %i[show edit update destroy]
  before_action :set_form_collections, only: %i[new create edit update]


  def index
    @learning_progresses = @child.learning_progresses
      .includes(:learning_objective, :school_year)
      .order(observed_on: :desc)
  end

  def show
  end

  def new
    @learning_progress = @child.learning_progresses.new
    @learning_progress.school_year = SchoolYear.current
  end

  def create
    @learning_progress = @child.learning_progresses.new(learning_progress_params)

    if @learning_progress.save
      redirect_to child_learning_progress_path(@child, @learning_progress),
                  notice: "Suivi pédagogique créé avec succès."
    else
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

    @learning_objectives = LearningObjective
      .includes(domain: :subject)
      .order(:title)

    @school_years = SchoolYear.order(start_date: :desc)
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
