class Message < ApplicationRecord
  belongs_to :sender, class_name: "User"
  belongs_to :conversation

  has_one_attached :image

  validates :body, length: { maximum: 280 }
  validate :body_or_image_present

  private

  def body_or_image_present
    errors.add(:base, "Message must have text or an image") unless body.present? || image.attached?
  end
end
