class Subject < ApplicationRecord
  has_many :domains, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  validates :position,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0
            },
            allow_nil: true
end
