require "json"

file_path = Rails.root.join("db/data/programme_francais_cycle_2.json")
data = JSON.parse(File.read(file_path))

ActiveRecord::Base.transaction do
  # 1. Retrouver la version du programme existante
  curriculum_version = CurriculumVersion.find_by!(
    official_reference: data["official_reference"]
  )

  # 2. Retrouver les niveaux scolaires existants
  grade_levels = GradeLevel.where(code: %w[CP CE1 CE2]).index_by(&:code)

  missing_levels = %w[CP CE1 CE2] - grade_levels.keys
  raise "Niveaux scolaires manquants : #{missing_levels.join(', ')}" if missing_levels.any?

  # 3. Importer les matières, domaines et objectifs
  data.fetch("subjects").each do |subject_data|
    subject = Subject.find_by!(name: subject_data["name"])

    subject_data.fetch("domains").each do |domain_data|
      domain = subject.domains.find_by!(name: domain_data["name"])

      domain_data.fetch("objectives").each do |objective_data|
        # Créer ou retrouver la compétence parente
        parent = LearningObjective.find_or_initialize_by(
          code: objective_data["code"],
          curriculum_version: curriculum_version
        )

        parent.assign_attributes(
          domain: domain,
          title: objective_data["title"],
          description: objective_data["description"],
          objective_type: objective_data["objective_type"],
          position: objective_data["position"],
          parent: nil
        )

        parent.save!

        # Créer ou retrouver les objectifs enfants
        objective_data.fetch("children").each do |child_data|
          child = LearningObjective.find_or_initialize_by(
            code: child_data["code"],
            curriculum_version: curriculum_version
          )

          child.assign_attributes(
            domain: domain,
            title: child_data["title"],
            description: child_data["description"],
            objective_type: child_data["objective_type"],
            parent: parent
          )

          child.save!

          # Associer chaque objectif à son niveau scolaire
          child_data.fetch("grade_levels").each do |grade_data|
            grade_level = grade_levels.fetch(grade_data["code"])

            association = ObjectiveGradeLevel.find_or_initialize_by(
              learning_objective: child,
              grade_level: grade_level
            )

            association.expectation_type = grade_data["expectation_type"]
            association.save!
          end
        end
      end
    end
  end
end

puts "Import du programme de français du cycle 2 terminé !"
