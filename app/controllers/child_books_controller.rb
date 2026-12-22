
class ChildBooksController < ApplicationController
  before_action :set_child
  before_action :set_child_book, only: %i[show edit update destroy]

  def index
    @child_books = @child.child_books
      .includes(:book, :school_year)
      .order(finished_on: :desc, created_at: :desc)
  end

  def show
  end

  def new
    @child_book = @child.child_books.new
    @books = Book.order(:title)
  end

  def create
    @child_book = @child.child_books.new(child_book_params)

    title = params[:book_title].to_s.strip

    if title.blank?
      @child_book.errors.add(:base, "Le titre du livre est obligatoire.")
      return render_new_with_data
    end

    # Retrouver ou créer le livre
    @child_book.book = Book.find_or_initialize_by(title: title)

    @child_book.book.assign_attributes(
      author: params[:book_author],
      publisher: params[:book_publisher]
    )

    # Attribuer automatiquement l'année scolaire en cours
    @child_book.school_year = SchoolYear.current

    if @child_book.school_year.nil?
      @child_book.errors.add(
        :base,
        "Aucune année scolaire en cours n'a été trouvée."
      )
      return render_new_with_data
    end

    if @child_book.book.save && @child_book.save
      redirect_to child_child_books_path(@child),
                  notice: "Livre enregistré avec succès !"
    else
      render_new_with_data
    end
  end

  def edit
    @books = Book.order(:title)
  end

  def update
    title = params[:book_title].to_s.strip

    if title.blank?
      @child_book.errors.add(:base, "Le titre du livre est obligatoire.")
      return render_edit_with_data
    end

    @child_book.book.assign_attributes(
      title: title,
      author: params[:book_author],
      publisher: params[:book_publisher]
    )

    @child_book.assign_attributes(child_book_params)

    if @child_book.book.save && @child_book.save
      redirect_to child_child_book_path(@child, @child_book),
                  notice: "Livre mis à jour avec succès !",
                  status: :see_other
    else
      render_edit_with_data
    end
  end

  def destroy
    @child_book.destroy

    redirect_to child_child_books_path(@child),
                notice: "Lecture supprimée avec succès !",
                status: :see_other
  end

  private

  def set_child
    @child = current_user.children.find(params[:child_id])
  end

  def set_child_book
    @child_book = @child.child_books.find(params[:id])
  end

  def child_book_params
    params.require(:child_book).permit(:comment)
  end

  def render_new_with_data
    @books = Book.order(:title)
    render :new, status: :unprocessable_entity
  end

  def render_edit_with_data
    @books = Book.order(:title)
    render :edit, status: :unprocessable_entity
  end
end
