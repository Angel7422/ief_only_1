class CurriculumVersion < ApplicationRecord
  attr_accessor :data_files
  has_many :learning_objectives, dependent: :destroy

  has_many :curriculum_imports, dependent: :destroy

  has_many :domains, -> { distinct },
           through: :learning_objectives

  has_many :subjects, -> { distinct },
           through: :domains
end
