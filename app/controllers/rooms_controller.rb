class RoomsController < ApplicationController
  before_action :authenticate_user!,
                only: %i[own new create edit update destroy]

  before_action :set_room, only: :show
  before_action :set_owned_room, only: %i[edit update destroy]

  # 全ユーザーの施設一覧・検索結果
  def index
    @rooms = Room.all

    # エリア検索
    area = params[:area].to_s.strip

    if area.present?
      @rooms = @rooms.where(
        "address LIKE ?",
        "%#{area}%"
      )
    end

    # フリーワード検索
    keyword = params[:keyword].to_s.strip

    if keyword.present?
      search_word = "%#{keyword}%"

      @rooms = @rooms.where(
        "name LIKE ? OR description LIKE ?",
        search_word,
        search_word
      )
    end

    @rooms = @rooms.order(created_at: :desc)
  end

  # ログイン中のユーザーが登録した施設一覧
  def own
    @rooms = current_user.rooms.order(created_at: :desc)
  end

  def show
    @reservation = Reservation.new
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
    redirect_to own_rooms_path, notice: "施設を削除しました。"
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
