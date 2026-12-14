class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :rooms, dependent: :destroy
  has_many :reservations, dependent: :destroy

  has_one_attached :avatar

  validates :name, presence: true
  validate :validate_avatar

  private

  def validate_avatar
    return unless avatar.attached?

    allowed_types = %w[image/png image/jpeg image/webp]

    unless allowed_types.include?(avatar.blob.content_type)
      errors.add(:avatar, "はPNG・JPEG・WebP形式にしてください。")
    end

    if avatar.blob.byte_size > 5.megabytes
      errors.add(:avatar, "は5MB以下にしてください。")
    end
  end
end
