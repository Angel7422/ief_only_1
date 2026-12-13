class AddDataFileToCurriculumVersions < ActiveRecord::Migration[8.1]
  def change
    add_column :curriculum_versions, :data_file, :string
  end
end
