class Ecole < ApplicationRecord
  ETAPES = ["Prospect", "Démo faite", "Inscrite", "Actif", "Perdue"].freeze
  validates :etape, inclusion: { in: ETAPES }
  belongs_to :membre, optional: true
  has_many :contacts
  has_many :echanges
  has_many :relances
  before_save :renseigner_date_inscription
   def renseigner_date_inscription
     if etape_changed? && etape == "Inscrite"
      self.inscrite_le = Date.today
      inscrite_le = Date.today 
     end
   end
  def relance_echue?
  relances.where("date_prevue <= ? AND etat = ?", Date.today, "à relancer").exists?
end
  def perte_usage?
  dernier = echanges.maximum(:date)
  return false if dernier.nil?
  return false if etape == "Perdue"
  (Date.today - dernier) > 30
 end
 def demo_sans_suite?
  return false unless etape == "Démo faite"
  dernier = echanges.where(type_echan: "démo").maximum(:date)
  return false if dernier.nil?
  (Date.today - dernier) > 7
 end
  def inscrite_sans_demarrage?
  return false unless etape == "Inscrite"
  reference = echanges.maximum(:date) || inscrite_le || created_at.to_date
  (Date.today - reference) > 14
end
 def a_relancer?
  relance_echue? || perte_usage? || demo_sans_suite? || inscrite_sans_demarrage?
 end

 def motifs_relance
  motifs = []
  motifs << "Relance échue" if relance_echue?
  motifs << "Perte d'usage" if perte_usage?
  motifs << "Démo sans suite" if demo_sans_suite?
  motifs << "Inscrite sans démarrage" if inscrite_sans_demarrage?
  motifs
 end 
 validates :motif_perte, presence: true, if: -> { etape == "Perdue" }
end
