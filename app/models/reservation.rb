
class Reservation < ApplicationRecord
  belongs_to :user
  belongs_to :room

  # 必須項目
  validates :checkin_at, presence: true
  validates :checkout_at, presence: true
  validates :guest_count,
            presence: true,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 1
            }

  # チェックイン日が本日以降であること
  validate :checkin_at_cannot_be_in_the_past

  # チェックアウト日がチェックイン日より後であること
  validate :checkout_at_must_be_after_checkin_at

  # 宿泊日数を計算
  def stay_nights
    return unless checkin_at.present? && checkout_at.present?

    (checkout_at - checkin_at).to_i
  end

  # 宿泊日数・施設料金・人数から合計金額を計算
  def total_price
    nights = stay_nights

    return unless nights&.positive?
    return unless room&.price.present? && guest_count.to_i.positive?

    nights * room.price * guest_count
  end

  private

  def checkin_at_cannot_be_in_the_past
    return if checkin_at.blank?

    if checkin_at < Date.current
      errors.add(:checkin_at, "は本日以降の日付を選択してください。")
    end
  end

  def checkout_at_must_be_after_checkin_at
    return if checkin_at.blank? || checkout_at.blank?

    if checkout_at <= checkin_at
      errors.add(:checkout_at, "はチェックイン日より後の日付を選択してください。")
    end
  end
end
