class Project < ApplicationRecord
  has_one_attached :thumbnail

  validates :name, presence: true
  validates :slug, uniqueness: true, allow_blank: true

  scope :featured, -> { where(is_featured: true) }
  scope :ordered, -> { order(:position) }
end
