
require "json"

class CurriculumImporter
  def self.call(file_paths:, curriculum_version:, cycle_code:)
    cycle = Cycle.find_by!(code: cycle_code)

    CurriculumVersion.transaction do
      filenames = file_paths.map { |path| File.basename(path) }

      if filenames.uniq.size != filenames.size
        raise ArgumentError, "Un même fichier a été sélectionné plusieurs fois."
      end

      already_imported = curriculum_version.curriculum_imports
        .where(filename: filenames)
        .pluck(:filename)

      if already_imported.any?
        raise ArgumentError,
              "Fichier(s) déjà importé(s) : #{already_imported.join(', ')}"
      end

      file_paths.each do |file_path|
        data = JSON.parse(File.read(file_path))

        data.fetch("subjects").each do |subject_data|
          subject = Subject.find_or_initialize_by(
            name: subject_data.fetch("name")
          )

          subject.update!(
            position: subject_data["position"]
          )

          subject_data.fetch("domains").each do |domain_data|
            domain = Domain.find_or_initialize_by(
              subject: subject,
              name: domain_data.fetch("name")
            )

            domain.update!(
              description: domain_data["description"],
              position: domain_data["position"]
            )

            domain_data.fetch("objectives").each do |objective_data|
              import_objective(
                objective_data,
                domain: domain,
                curriculum_version: curriculum_version,
                cycle: cycle
              )
            end
          end
        end

        curriculum_version.curriculum_imports.create!(
          filename: File.basename(file_path)
        )
      end
    end

    puts "Importation terminée avec succès !"
  end

  def self.import_objective(
    data,
    domain:,
    curriculum_version:,
    cycle:,
    parent: nil
  )
    objective = LearningObjective.find_or_initialize_by(
      curriculum_version: curriculum_version,
      code: data.fetch("code")
    )

    objective.update!(
      domain: domain,
      parent: parent,
      title: data.fetch("title"),
      description: data["description"],
      objective_type: data["objective_type"],
      position: data["position"]
    )

    data.fetch("grade_levels", []).each do |level_data|
      grade_level = GradeLevel.find_by!(
        code: level_data.fetch("code"),
        cycle: cycle
      )

      association = ObjectiveGradeLevel.find_or_initialize_by(
        learning_objective: objective,
        grade_level: grade_level
      )

      association.update!(
        expectation_type: level_data["expectation_type"]
      )
    end

    data.fetch("children", []).each do |child_data|
      import_objective(
        child_data,
        domain: domain,
        curriculum_version: curriculum_version,
        cycle: cycle,
        parent: objective
      )
    end

    objective
  end
end
