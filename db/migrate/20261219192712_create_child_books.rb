class CreateChildBooks < ActiveRecord::Migration[8.1]
  def change
    create_table :child_books do |t|
      t.references :child, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true
      t.references :school_year, null: false, foreign_key: true
      t.date :started_on
      t.date :finished_on
      t.string :status
      t.text :comment

      t.timestamps
    end
  end
end
