class CategoriesController < ApplicationController
  def index
    categories = Category.all
    render json: categories
  end

  def create
    unless user_exists?(params[:user_id])
      return render json: { error: "User not found" }, status: :not_found
    end
    category = Category.new(category_params)
    if category.save
      render json: category, status: :created
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    category = Category.find(params[:id])
    render json: category
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Category not found" }, status: :not_found
  end

  def update
    category = Category.find(params[:id])
    if category.update(category_params)
      render json: category
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Category nor found" }
  end

  def destroy
    category = Category.find(params[:id])
    category.destroy
    render json: { message: "Category deleted" }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Category not found" }, status: :not_found
  end

  private

  def category_params
    params.require(:category).permit(:name, :description )
  end

  def user_exists?(user_id)
    response = Faraday.get("http://localhost:3001/users/#{user_id}")
    response.success?
  rescue Faraday::ConnectionFailed
    false
  end
end
