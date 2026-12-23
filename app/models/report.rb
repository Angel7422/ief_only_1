class Report < ApplicationRecord
  belongs_to :child
  belongs_to :school_year

  store_accessor :data_snapshot,
                 :child_presentation,
                 :interests,
                 :daily_rhythm,
                 :pedagogy,
                 :learning_adjustments
end
