
class ReportsController < ApplicationController
  before_action :set_child
  before_action :set_report, only: [ :show, :edit, :update, :destroy, :pdf, :preview ]
  before_action :build_report, only: [ :new ]
  before_action :set_activities, only: [ :new, :edit ]
  before_action :set_learning_progresses, only: [:new, :edit]
  before_action :set_child_books, only: [:new, :edit]
  before_action :set_calendar_months, only: [:show, :preview, :pdf]

  def index
    @reports = @child.reports.order(created_at: :desc)
  end

  def new

  end

  def create
    @report = @child.reports.build(report_params)

    capture_data_snapshot

    if @report.save
      redirect_to child_report_path(@child, @report),
                  notice: "Le dossier pédagogique a bien été créé."
    else
      set_activities
      set_learning_progresses
      set_child_books

      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def preview
    set_calendar_months
    render template: "reports/pdf"
  end

  def pdf
    html = render_to_string(
      template: "reports/pdf",
      layout: "pdf",
      formats: [ :html ]
    )
    
    pdf = Grover.new(
      html,
      format: "A4",
      wait_until: "networkidle0"
    ).to_pdf

    send_data pdf,
              filename: "dossier-pedagogique-#{@report.id}.pdf",
              type: "application/pdf",
              disposition: "attachment"
  end

  def edit
  end

  def update
    if @report.update(report_params)
      capture_data_snapshot
      @report.save

      redirect_to child_report_path(@child, @report),
                  notice: "Le dossier pédagogique a bien été modifié."
    else
      set_activities
      set_learning_progresses
      set_child_books

      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @report.destroy

    redirect_to child_reports_path(@child),
                notice: "Le dossier pédagogique a bien été supprimé."
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def set_report
    @report = @child.reports.find(params[:id])
  end

  def report_params
    params.require(:report).permit(
      :school_year_id,
    :title,
    :period_start,
    :period_end,
    :summary,
    :child_presentation,
    :interests,
    :daily_rhythm,
    :pedagogy,
    :learning_adjustments
    )
  end

  def set_activities
    return @activities = @child.activities.none unless @report.school_year

    @activities = @child.activities
                        .where(
                          activity_date: @report.school_year.start_date..@report.school_year.end_date
                        )
                        .order(activity_date: :asc)
  end

  def build_report
    @report = @child.reports.build
    @report.school_year = @child.school_years.order(start_date: :desc).first
  end

  def set_learning_progresses
    return @learning_progresses = @child.learning_progresses.none unless @report.school_year

    @learning_progresses = @child.learning_progresses
                                .includes(:learning_objective)
                                .where(school_year: @report.school_year)
                                .order(:status)
  end

  def set_child_books
    return @child_books = @child.child_books.none unless @report.school_year

    @child_books = @child.child_books
                        .includes(:book)
                        .where(school_year: @report.school_year)
                        .order(:started_on)
  end

  def capture_data_snapshot
      return unless @report.school_year

      school_year = @report.school_year

      activities = @child.activities
                        .includes(:observations)
                        .where(
                          activity_date: school_year.start_date..school_year.end_date
                        )
                        .order(:activity_date)

      learning_progresses = @child.learning_progresses
                                  .includes(:learning_objective)
                                  .where(school_year: school_year)

      child_books = @child.child_books
                          .includes(:book)
                          .where(school_year: school_year)
                          .order(:started_on)

      snapshot = (@report.data_snapshot || {}).deep_dup

      snapshot["activities"] = activities.map do |activity|
        {
          title: activity.title,
          activity_type: activity.activity_type,
          description: activity.description,
          activity_date: activity.activity_date,
          observations: activity.observations.map do |observation|
            {
              content: observation.content,
              observed_at: observation.observed_at
            }
          end
        }
      end

      snapshot["learning_progresses"] = learning_progresses.map do |progress|
        {
          objective: progress.learning_objective.title,
          status: progress.status,
          observed_on: progress.observed_on,
          comment: progress.comment
        }
      end

      snapshot["books"] = child_books.map do |child_book|
        {
          title: child_book.book.title,
          author: child_book.book.author,
          started_on: child_book.started_on,
          finished_on: child_book.finished_on,
          status: child_book.status,
          comment: child_book.comment
        }
      end

      @report.data_snapshot = snapshot
    end

    def set_calendar_months
      return @calendar_months = [] unless @report.period_start && @report.period_end
      return @calendar_months = [] if @report.period_start > @report.period_end

      current_month = @report.period_start.beginning_of_month
      last_month = @report.period_end.beginning_of_month

      @calendar_months = []

      while current_month <= last_month
        month_start = current_month
        month_end = current_month.end_of_month

        @calendar_months << {
          date: month_start,
          weeks: (
            month_start.beginning_of_week(:monday)..
            month_end.end_of_week(:monday)
          ).to_a.in_groups_of(7)
        }

        current_month = current_month.next_month
      end
    end
end
