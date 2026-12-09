class Subject < ApplicationRecord
  has_many :domains, dependent: :destroy
  validates :name, presence: true
end
