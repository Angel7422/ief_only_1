class ChildrenController < ApplicationController
  before_action :set_child, only: %i[show edit update destroy]
  def index
    @children = current_user.children
  end

  def new
    @child = current_user.children.new
  end


def create
  # Préparer le nouvel enfant avec les informations du formulaire
  @child = current_user.children.new(child_params)

  # Récupérer automatiquement l'année scolaire en cours
  @school_year = SchoolYear.current

  # Vérifier qu'une année scolaire existe
  unless @school_year
    @child.errors.add(:base, "Aucune année scolaire en cours n'a été trouvée.")
    return render :new, status: :unprocessable_entity
  end

  # Enregistrer l'enfant et son rattachement dans une seule transaction
  begin
    ActiveRecord::Base.transaction do

      # Enregistrer l'enfant
      @child.save!

      # Créer son rattachement à l'année scolaire et au niveau choisi
      ChildSchoolYear.create!(
        child: @child,
        school_year: @school_year,
        grade_level_id: params[:grade_level_id]
      )

    end

    # Rediriger vers l'espace de l'enfant après réussite
    redirect_to child_path(@child), notice: "Enfant créé avec succès !"

  rescue ActiveRecord::RecordInvalid => e

    # Afficher les erreurs si l'enfant ou son rattachement est invalide
    @child.errors.add(:base, e.message)
    render :new, status: :unprocessable_entity
  end
end


# def create
#   @child = current_user.children.new(child_params)
  
#   if @child.save
#     ChildSchoolYear.create!(
#       child: @child,
#       school_year_id: params[:school_year_id],
#       grade_level_id: params[:grade_level_id]
#     )

#     redirect_to child_path(@child), notice: "Enfant créé avec succès !"
#   else
#     render :new, status: :unprocessable_entity
#   end
# end



  def edit
  end

def show
  @subjects = Subject.order(:position)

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
