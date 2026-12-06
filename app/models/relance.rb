class Relance < ApplicationRecord
  belongs_to :ecole
  belongs_to :membre
  validates :date_prevue, presence: true
  validates :raison, presence: true
  validates :etat, inclusion: { in: ["à relancer", "faite"] }
  validates :date_faite, presence: true, if: :faite?
  validates :date_faite, absence: true, unless: :faite?
def faite?
    etat == "faite"
  end
end
