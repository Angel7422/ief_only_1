class CurriculumImport < ApplicationRecord
  belongs_to :curriculum_version

  validates :filename, presence: true, uniqueness: true
end
