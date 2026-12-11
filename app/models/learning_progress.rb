class LearningProgress < ApplicationRecord
  belongs_to :child
  belongs_to :learning_objective
  belongs_to :school_year

  validates :status, presence: true

  validates :learning_objective_id,
            uniqueness: {
              scope: [ :child_id, :school_year_id ],
              message: "est déjà suivi pour cet enfant et cette année scolaire"
            }
end
