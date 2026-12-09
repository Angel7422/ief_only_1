
class SchoolYearsController < ApplicationController
  before_action :set_school_year, only: %i[show edit update destroy]

  def index
    @school_years = SchoolYear.order(start_date: :desc)
  end

  def show
  end

  def new
    @school_year = SchoolYear.new
  end

  def create
    @school_year = SchoolYear.new(school_year_params)

    if @school_year.save
      redirect_to school_year_path(@school_year),
                  notice: "Année scolaire créée avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @school_year.update(school_year_params)
      redirect_to school_year_path(@school_year),
                  notice: "Année scolaire modifiée avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @school_year.destroy

    redirect_to school_years_path,
                notice: "Année scolaire supprimée avec succès."
  rescue ActiveRecord::InvalidForeignKey
    redirect_to school_years_path,
                alert: "Impossible de supprimer cette année scolaire car elle est utilisée."
  end

  private

  def set_school_year
    @school_year = SchoolYear.find(params[:id])
  end

  def school_year_params
    params.require(:school_year).permit(
      :name,
      :start_date,
      :end_date
    )
  end
end
