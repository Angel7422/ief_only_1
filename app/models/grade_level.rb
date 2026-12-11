class GradeLevel < ApplicationRecord
  belongs_to :cycle

  has_many :objective_grade_levels, dependent: :destroy
  has_many :learning_objectives, through: :objective_grade_levels

  has_many :child_school_years, dependent: :destroy
  has_many :children, through: :child_school_years

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :position,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 },
            allow_nil: true
end
