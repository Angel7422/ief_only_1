class Book < ApplicationRecord
  has_many :child_books, dependent: :destroy
  has_many :children, through: :child_books
end
