class Cycle < ApplicationRecord
  has_many :grade_levels, dependent: :restrict_with_error

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
end
