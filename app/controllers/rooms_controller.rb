
class RoomsController < ApplicationController
  before_action :authenticate_user!,
                only: %i[index new create edit update destroy]

  before_action :set_room, only: :show
  before_action :set_owned_room, only: %i[edit update destroy]

  def index
    @rooms = current_user.rooms.order(created_at: :desc)
  end

  def show
  end

  def new
    @room = current_user.rooms.build
  end

  def create
    @room = current_user.rooms.build(room_params)

    if @room.save
      redirect_to @room, notice: "施設を登録しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @room.update(room_params)
      redirect_to @room, notice: "施設を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @room.destroy
    redirect_to rooms_path, notice: "施設を削除しました。"
  end

  private

  def set_room
    @room = Room.find(params[:id])
  end

  def set_owned_room
    @room = current_user.rooms.find(params[:id])
  end

  def room_params
    params.require(:room).permit(
      :name,
      :description,
      :price,
      :address,
      :image
    )
  end
end
