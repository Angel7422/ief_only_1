class CyclesController < ApplicationController
  before_action :set_cycle, only: %i[show edit update destroy]

  # GET /cycles
  def index
    @cycles = Cycle.includes(:grade_levels).order(:code)
  end

  # GET /cycles/:id
  def show
    @grade_levels = @cycle.grade_levels.order(:position)
  end

  # GET /cycles/new
  def new
    @cycle = Cycle.new
  end

  # POST /cycles
  def create
    @cycle = Cycle.new(cycle_params)

    if @cycle.save
      redirect_to @cycle, notice: "Cycle créé avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /cycles/:id/edit
  def edit
  end

  # PATCH /cycles/:id
  def update
    if @cycle.update(cycle_params)
      redirect_to @cycle, notice: "Cycle modifié avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /cycles/:id
  def destroy
    if @cycle.destroy
      redirect_to cycles_path, notice: "Cycle supprimé avec succès."
    else
      redirect_to cycle_path(@cycle),
                  alert: @cycle.errors.full_messages.to_sentence
    end
  end

  private

  def set_cycle
    @cycle = Cycle.find(params[:id])
  end

  def cycle_params
    params.require(:cycle).permit(:name, :code)
  end
end
