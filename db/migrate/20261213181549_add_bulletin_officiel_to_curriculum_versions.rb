class AddBulletinOfficielToCurriculumVersions < ActiveRecord::Migration[8.1]
  def change
    add_column :curriculum_versions, :bulletin_officiel, :string
  end
end
