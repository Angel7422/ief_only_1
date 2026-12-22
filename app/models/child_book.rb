class ChildBook < ApplicationRecord
  belongs_to :child
  belongs_to :book
  belongs_to :school_year
end
