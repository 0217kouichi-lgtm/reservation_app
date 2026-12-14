
class ReservationsController < ApplicationController
  before_action :authenticate_user!

  before_action :set_room,
                only: %i[new confirm create]

  # 予約入力画面
  def new
    @reservation = current_user.reservations.build(room: @room)
  end

  # 予約確認画面
  def confirm
    @reservation = current_user.reservations.build(reservation_params)
    @reservation.room = @room

    if @reservation.valid?
      @stay_nights = @reservation.stay_nights
      @total_price = @reservation.total_price
    else
      render "rooms/show", status: :unprocessable_entity
    end
  end
  # 予約確定処理
  def create
    @reservation = current_user.reservations.build(reservation_params)
    @reservation.room = @room

    if @reservation.save
      redirect_to reservations_path,
                  notice: "予約が完了しました。",
                  status: :see_other
    else
      render "rooms/show", status: :unprocessable_entity
    end
  end

  # 自分の予約一覧
  def index
    @reservations = current_user.reservations
                                .includes(:room)
                                .order(created_at: :desc)
  end

  private

  # 予約対象の施設を取得
  def set_room
    @room = Room.find(params[:room_id])
  end

  # 予約フォームから受け取る項目を制限
  def reservation_params
    params.require(:reservation).permit(
      :checkin_at,
      :checkout_at,
      :guest_count
    )
  end
end
