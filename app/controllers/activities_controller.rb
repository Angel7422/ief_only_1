class ActivitiesController < ApplicationController
  before_action :set_child
  before_action :set_activity, only: %i[show edit update destroy]
  before_action :set_activities, only: %i[index new create edit update]

  def index
    @activities = @child.activities
  end

  def new
    @activity = @child.activities.new
  end

  def create
    @activity = @child.activities.new(activity_params)


    if @activity.save
      redirect_to child_activities_path(@child), notice: "Activité créée avec succès !"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def edit
  end

  def update
    if @activity.update(activity_params)
      redirect_to child_activities_path(@child), notice: "Activité modifiée avec succès !"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @activity.destroy!

    redirect_to child_activities_path(@child),
                status: :see_other,
                notice: "L'activité a été supprimée."
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def set_activity
    @activity = @child.activities.find(params[:id])
    @activities = @child.activities.where.not(activity_date: nil)
  end

  def set_activities
    @activities = @child.activities.where.not(activity_date: nil)
  end


  def activity_params
    params.require(:activity).permit(:title, :description, :activity_date)
  end
end
