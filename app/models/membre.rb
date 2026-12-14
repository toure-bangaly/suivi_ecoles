class Membre < ApplicationRecord
  ROLES = ["terrain", "admin"].freeze

  has_secure_password

  has_many :contacts
  has_many :echanges
  has_many :relances
  has_many :ecoles

  validates :num, presence: true, uniqueness: true
  validates :num, format: { with: /\A\d{10}\z/, message: "doit contenir 10 chiffres" }
  validates :role, inclusion: { in: ROLES }
  validates :password, format: { with: /\A\d{4}\z/ }, if: -> { password.present? }

  def admin?
    role == "admin"
  end
end
