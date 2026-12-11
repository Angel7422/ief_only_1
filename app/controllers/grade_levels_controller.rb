class GradeLevelsController < ApplicationController
  before_action :set_grade_level, only: %i[show edit update destroy]
  before_action :set_cycles, only: %i[new create edit update]

  # GET /grade_levels
  def index
    @cycles = Cycle.includes(:grade_levels).order(:code)
  end

  # GET /grade_levels/:id
  def show
    @cycle = @grade_level.cycle

    @learning_objectives = @grade_level.learning_objectives
      .includes(domain: :subject)
      .order(:title)
  end

  # GET /grade_levels/new
  def new
    @grade_level = GradeLevel.new
  end

  # POST /grade_levels
  def create
    @grade_level = GradeLevel.new(grade_level_params)

    if @grade_level.save
      redirect_to @grade_level,
                  notice: "Niveau scolaire créé avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /grade_levels/:id/edit
  def edit
  end

  # PATCH /grade_levels/:id
  def update
    if @grade_level.update(grade_level_params)
      redirect_to @grade_level,
                  notice: "Niveau scolaire modifié avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /grade_levels/:id
  def destroy
    if @grade_level.destroy
      redirect_to grade_levels_path,
                  notice: "Niveau scolaire supprimé avec succès."
    else
      redirect_to grade_level_path(@grade_level),
                  alert: @grade_level.errors.full_messages.to_sentence
    end
  end

  private

  def set_grade_level
    @grade_level = GradeLevel.find(params[:id])
  end

  def set_cycles
    @cycles = Cycle.order(:code)
  end

  def grade_level_params
    params.require(:grade_level).permit(
      :cycle_id,
      :name,
      :code,
      :position
    )
  end
end
