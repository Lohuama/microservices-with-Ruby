class PostsController < ApplicationController
  def index
    posts = Post.all
    render json: posts
  end

  def show
    post = Post.find(params[:id])
    render json: post
    rescue ActiveRecord::RecordNotFound
    #rescue captura o erro e retorna como mensagem amigavel, ex: status 404
      render json: { error: "Post not found" }, status: :not_found
  end

  def create
    #vai ve se o usuario existe no microservico do user service
    unless user_exists?(post_params[:user_id])
      return render json: { error: "User not found" }, status: :not_found
    end

    unless category_exists?(post_params[:category_id])
      return render json: {error: "Category not found"}, status: :not_found
    end
    post = Post.new(post_params)
    if post.save
      render json: post, status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def post_params
    params.require(:post).permit(:title, :body, :user_id, :category_id)
  end

  def user_exists?(user_id)
    response = Faraday.get("http://localhost:3001/users/#{user_id}")
    response.success?
  rescue Faraday::ConnectionFailed
    false
  end

  def category_exists?(category_id)
    response = Faraday.get("http://localhost:3002/categories/#{category_id}")
    response.success?
  rescue Faraday::ConnectionFailed
    false
  end

end
