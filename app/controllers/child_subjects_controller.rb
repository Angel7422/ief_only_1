class ChildSubjectsController < ApplicationController
  before_action :set_child
  before_action :set_subject

  def show
    @learning_progresses = @child.learning_progresses
      .joins(learning_objective: :domain)
      .where(domains: { subject_id: @subject.id })
      .includes(learning_objective: :domain)
      .order(:observed_on)
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def set_subject
    @subject = Subject.find(params[:id])
  end
end
