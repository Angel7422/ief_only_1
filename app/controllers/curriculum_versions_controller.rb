class CurriculumVersionsController < ApplicationController
  before_action :set_curriculum_version, only: %i[show edit update destroy]
  def index
    @curriculum_versions = CurriculumVersion.order(published_at: :desc)
  end

  def show
    # @curriculum_version = CurriculumVersion.find(params[:id])

    @subjects = @curriculum_version.subjects
      .includes(:domains)
      .order(:position)
  end

  def new
    @curriculum_version = CurriculumVersion.new
    @available_json_files = available_json_files
  end

  def create
    @curriculum_version = CurriculumVersion.new(curriculum_version_params)

    selected_files = Array(@curriculum_version.data_files).reject(&:blank?)

    CurriculumVersion.transaction do
      @curriculum_version.save!

      if selected_files.any?
        import_curriculum_data!(selected_files)
      end
    end

    redirect_to curriculum_version_path(@curriculum_version),
                notice: "Référentiel créé et programmes importés avec succès !"

  rescue ActiveRecord::RecordInvalid,
        ActiveRecord::RecordNotFound,
        JSON::ParserError,
        KeyError,
        Errno::ENOENT,
        ArgumentError => e

    @curriculum_version.errors.add(:base, "Erreur : #{e.message}")
    @available_json_files = available_json_files

    render :new, status: :unprocessable_entity
  end

  def edit
    @available_json_files = available_json_files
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
    params.require(:curriculum_version).permit(
      :name,
      :official_reference,
      :bulletin_officiel,
      :source_url,
      :published_at,
      :effective_from,
      :effective_until,
      data_files: []
    )
  end

  def available_json_files
    Dir.glob(Rails.root.join("db", "data", "*.json"))
      .map { |path| File.basename(path) }
      .sort
  end

  def import_curriculum_data!(filenames)
    files = available_json_files

    unless (filenames - files).empty?
      raise ArgumentError, "Un ou plusieurs fichiers JSON sont introuvables."
    end

    file_paths = filenames.map do |filename|
      Rails.root.join("db", "data", filename)
    end

    CurriculumImporter.call(
      file_paths: file_paths,
      curriculum_version: @curriculum_version,
      cycle_code: "C2"
    )
  end
end
