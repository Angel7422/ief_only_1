class SubjectsController < ApplicationController
  def index
    @subjects = Subject.includes(:domains).order(:position, :name)
  end

  def show
    @subject = Subject.find(params[:id])
    @domains = @subject.domains.order(:position)
  end

  private

  def subject_params
    params.require(:subject).permit(:name, :description, :position)
  end
end
