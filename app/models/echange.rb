class Echange < ApplicationRecord
  TYPES = ["Appel", "WhatsApp", "Visite", "Démo", "Autre"].freeze
  RESULTATS = ["Positif", "Neutre", "Négatif"].freeze

  belongs_to :ecole
  belongs_to :membre

  validates :type_echan, presence: true, inclusion: { in: TYPES }
  validates :date, presence: true
  validates :resultat, presence: true, inclusion: { in: RESULTATS }
  validates :note, length: { maximum: 2000 }, allow_blank: true
end
