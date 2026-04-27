class UsersController < ApplicationController
  def index
    users = User.all
    render json: users
  end

  def show
    user = User.find(params[:id])
    render json: user
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def create
    user = User.new(user_params)
    if user.save
      #publicando evento no kafka
      Karafka.producer.produce_async(
        topic: 'user_created',
        payload: { id: user.id, name: user.name, email: user.email }.to_json
      )
      render json: user, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email)
  end
end