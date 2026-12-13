class CreateCurriculumImports < ActiveRecord::Migration[8.1]
  def change
    create_table :curriculum_imports do |t|
      t.references :curriculum_version, null: false, foreign_key: true
      t.string :filename, null: false

      t.timestamps
    end

    add_index :curriculum_imports,
              [ :curriculum_version_id, :filename ],
              unique: true,
              name: "index_curriculum_imports_on_version_and_filename"
  end
end
