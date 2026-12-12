class AddCarryOverToLearningProgresses < ActiveRecord::Migration[8.1]
  def change
    # Permet de retrouver le suivi de l'année précédente
    add_reference :learning_progresses,
                  :carried_over_from,
                  foreign_key: {
                    to_table: :learning_progresses
                  },
                  index: true

    # Date à laquelle la compétence a été acquise
    add_column :learning_progresses,
               :acquired_at,
               :datetime

    # Empêche les doublons pour un enfant,
    # une compétence et une année scolaire
    add_index :learning_progresses,
              [ :child_id, :learning_objective_id, :school_year_id ],
              unique: true,
              name: "index_learning_progresses_unique"
  end
end
