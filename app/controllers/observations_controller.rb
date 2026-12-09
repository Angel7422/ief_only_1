
class ObservationsController < ApplicationController
  before_action :set_child
  before_action :set_observation, only: %i[show edit update destroy]
  before_action :set_form_collections, only: %i[new create edit update]

  def index
    @observations = @child.observations
      .includes(:activity, :learning_objective)
      .order(observed_at: :desc)
  end

  def show
  end

  def new
    @observation = @child.observations.new
  end

  def create
    @observation = @child.observations.new(observation_params)

    unless valid_activity_objective_selection?
      render :new, status: :unprocessable_entity
      return
    end

    if @observation.save
      redirect_to child_observation_path(@child, @observation),
                  notice: "Observation créée avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @observation.assign_attributes(observation_params)

    unless valid_activity_objective_selection?
      render :edit, status: :unprocessable_entity
      return
    end

    if @observation.save
      redirect_to child_observation_path(@child, @observation),
                  notice: "Observation modifiée avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  def destroy
    @observation.destroy

    redirect_to child_observations_path(@child),
                notice: "Observation supprimée avec succès."
  end

  def learning_objectives
    activity = @child.activities.find(params[:activity_id])

    objectives = activity.learning_objectives.order(:title)

    render json: objectives.map { |objective|
      {
        id: objective.id,
        title: objective.title
      }
    }
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def set_observation
    @observation = @child.observations.find(params[:id])
  end

  def set_form_collections
    @activities = @child.activities.order(activity_date: :desc)

    activity_id = params.dig(:observation, :activity_id) ||
                  @observation&.activity_id

    @learning_objectives = if activity_id.present?
      activity = @child.activities.find_by(id: activity_id)

      activity ? activity.learning_objectives.includes(:domain).order(:title) :
                 LearningObjective.none
    else
      LearningObjective.none
    end
  end

  def observation_params
    params.require(:observation).permit(
      :activity_id,
      :learning_objective_id,
      :observed_at,
      :content
    )
  end

  def valid_activity_objective_selection?
    activity = @child.activities.find_by(id: @observation.activity_id)

    objective = activity&.learning_objectives&.find_by(
      id: @observation.learning_objective_id
    )

    return true if activity && objective

    @observation.errors.add(
      :learning_objective,
      "doit être associé à l'activité sélectionnée."
    )

    false
  end
end
