class ChildrenController < ApplicationController
  before_action :set_child, only: %i[show edit update destroy]
  def index
    @children = current_user.children
  end

  def new
    @child = current_user.children.new
  end


def create
  @child = current_user.children.new(child_params)
  @school_year = SchoolYear.current
  @grade_level = GradeLevel.find_by(id: params[:grade_level_id])

  unless @school_year
    @child.errors.add(:base, "Aucune année scolaire en cours n'a été trouvée.")
    return render :new, status: :unprocessable_entity
  end

  unless @grade_level
    @child.errors.add(:base, "Veuillez choisir un niveau scolaire.")
    return render :new, status: :unprocessable_entity
  end

  begin
    ActiveRecord::Base.transaction do
      @child.save!

      ChildSchoolYear.create!(
        child: @child,
        school_year: @school_year,
        grade_level: @grade_level
      )

      @grade_level.learning_objectives.find_each do |objective|
        @child.learning_progresses.create!(
          learning_objective: objective,
          school_year: @school_year,
          status: "not_started"
        )
      end
    end

    redirect_to child_path(@child), notice: "Enfant créé avec succès !"

  rescue ActiveRecord::RecordInvalid => e
    @child.errors.add(:base, e.message)
    render :new, status: :unprocessable_entity
  end
end

  def edit
  end

def show
  @child_school_year = @child.child_school_years
    .includes(:grade_level)
    .joins(:school_year)
    .order("school_years.start_date DESC")
    .first

  @grade_level = @child_school_year&.grade_level

  @subjects = if @grade_level
    Subject
      .joins(domains: { learning_objectives: :grade_levels })
      .where(grade_levels: { id: @grade_level.id })
      .distinct
      .order(:position)
  else
    Subject.none
  end

  @learning_progresses = @child.learning_progresses
    .includes(:school_year, learning_objective: { domain: :subject })
    .order("school_years.start_date DESC, learning_objectives.title ASC")
    .references(:school_years, :learning_objectives)

  @progresses_by_year = @learning_progresses.group_by(&:school_year)
end

  def update
    if @child.update(child_params)
      redirect_to child_path(@child), notice: "Les informations concernant votre enfant ont été mis à jour avec succès !"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @child.destroy
    redirect_to children_path, notice: "Les informations sur votre enfant ont été supprimées avec succès."
  end

  private

  def set_child
    @child = current_user.children.find(params[:id])
  end

  def child_params
    params.require(:child).permit(:full_name, :birth_date, :cycle)
  end
end
