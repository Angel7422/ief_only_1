class ChildSchoolYearsController < ApplicationController
  before_action :set_child

  def new
    @child_school_year = @child.child_school_years.new
    @school_years = SchoolYear.order(:start_date)
    @grade_levels = GradeLevel.order(:id)
  end

  def create
    @child_school_year = @child.child_school_years.new(child_school_year_params)

    if @child_school_year.save
      redirect_to child_path(@child),
                  notice: "Année scolaire ajoutée avec succès !"
    else
      @school_years = SchoolYear.order(:start_date)
      @grade_levels = GradeLevel.order(:id)
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def child_school_year_params
    params.require(:child_school_year).permit(:school_year_id, :grade_level_id)
  end
end
