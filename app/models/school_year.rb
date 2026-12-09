class SchoolYear < ApplicationRecord
  has_many :child_school_years
  has_many :children, through: :child_school_years

  has_many :learning_progresses
  
  has_many :reports

  validates :name, presence: true, uniqueness: true
  validates :start_date, presence: true
  validates :end_date, presence: true

  validate :end_date_after_start_date

  def self.current
    today = Date.current
    
    find_by("start_date <= ? AND end_date >= ?", today, today)
  end

  private

  def end_date_after_start_date
    return if start_date.blank? || end_date.blank?

    if end_date <= start_date
      errors.add(:end_date, "doit être postérieure à la date de début")
    end
  end
  
end
