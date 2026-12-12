class LearningProgress < ApplicationRecord
  belongs_to :child
  belongs_to :learning_objective
  belongs_to :school_year

  belongs_to :carried_over_from,
            class_name: "LearningProgress",
            optional: true

  has_many :carried_over_to,
           class_name: "LearningProgress",
           foreign_key: :carried_over_from_id,
           dependent: :restrict_with_error

  validates :status, presence: true

  validates :learning_objective_id,
            uniqueness: {
              scope: [ :child_id, :school_year_id ],
              message: "est déjà suivi pour cet enfant et cette année scolaire"
            }

def carried_over?
    carried_over_from_id.present?
end

  # compétence a été acquise ?
  def acquired?
    status == "acquired"
  end

  # Pour valider l'acquisition d'une compétence
  def mark_as_acquired!
    update!(
      status: "acquired",
      acquired_at: Time.current
    )
  end
end
