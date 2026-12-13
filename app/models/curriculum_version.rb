class CurriculumVersion < ApplicationRecord
  has_many :learning_objectives, dependent: :destroy

  has_many :domains, -> { distinct },
           through: :learning_objectives

  has_many :subjects, -> { distinct },
           through: :domains
end
