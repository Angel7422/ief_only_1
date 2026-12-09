class CurriculumVersion < ApplicationRecord
  has_many :learning_objectives, dependent: :destroy
end
