class CurriculumVersionsController < ApplicationController
  before_action :set_curriculum_version, only: %i[show edit update destroy]
  def index
    @curriculum_versions = CurriculumVersion.order(published_at: :desc)
  end

  def show
    @curriculum_version = CurriculumVersion.find(params[:id])

    @subjects = @curriculum_version.subjects
      .includes(:domains)
      .order(:position)
  end

  def new
    @curriculum_version = CurriculumVersion.new
  end

  def create
    @curriculum_version = CurriculumVersion.new(curriculum_version_params)

    if @curriculum_version.save
      redirect_to curriculum_version_path(@curriculum_version),
                  notice: "Version du curriculum créée avec succès ! "
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @curriculum_version.update(curriculum_version_params)
      redirect_to curriculum_version_path(@curriculum_version), notice: "Version du curriculum mise à jour avec succès !", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @curriculum_version.destroy

    redirect_to curriculum_version_path, notice: "Version du curriculum supprimée ! ", status: :see_other
  end

  private

  def set_curriculum_version
    @curriculum_version = CurriculumVersion.find(params[:id])
  end

  def curriculum_version_params
    params.require(:curriculum_version).permit(:name, :official_reference, :source_url, :published_at, :effective_from, :effective_until)
  end
end
