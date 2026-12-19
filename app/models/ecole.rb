class Ecole < ApplicationRecord
  ETAPES = ["Prospect", "Démo faite", "Abonnée", "Perdue"].freeze
  STATUTS = ["active", "inactive", "brouillon"].freeze
TYPES = ["privé", "public", "mixte"].freeze
CYCLES = ["1er cycle", "2nd cycle", "1er et 2nd cycle"].freeze
validates :statut, inclusion: { in: STATUTS }, allow_blank: true
validates :type_ecole, inclusion: { in: TYPES }, allow_blank: true
validates :cycle, inclusion: { in: CYCLES }, allow_blank: true
validates :nombre_classes, :nombre_enseignants, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_blank: true
  validates :etape, inclusion: { in: ETAPES }
  belongs_to :membre, optional: true
  has_many :contacts
  has_many :echanges
  has_many :relances
  before_save :renseigner_date_inscription
   def renseigner_date_inscription
     if etape_changed? && etape == "Abonnée" && inscrite_le.nil?
      self.inscrite_le = Date.today
     end
   end
  def relance_echue?
  relances.where("date_prevue <= ? AND etat = ?", Date.today, "à relancer").exists?
end
  def perte_usage?
  dernier = echanges.maximum(:date)
  return false if dernier.nil?
  return false if etape == "Perdue"
  (Date.today - dernier.to_date) > 30
 end
 def demo_sans_suite?
  return false unless etape == "Démo faite"
  dernier = echanges.where(type_echan: "Démo").maximum(:date)
  return false if dernier.nil?
  (Date.today - dernier.to_date) > 7
 end
  def abonnee_sans_demarrage?
  return false unless etape == "Abonnée"
  reference = echanges.maximum(:date)&.to_date || inscrite_le || created_at.to_date
  (Date.today - reference) > 14
end
 def a_relancer?
  relance_echue? || perte_usage? || demo_sans_suite? || abonnee_sans_demarrage?
 end

 def motifs_relance
  motifs = []
  motifs << "Relance échue" if relance_echue?
  motifs << "Perte d'usage" if perte_usage?
  motifs << "Démo sans suite" if demo_sans_suite?
  motifs << "abonnee sans démarrage" if abonnee_sans_demarrage?
  motifs
 end 
 validates :motif_perte, presence: true, if: -> { etape == "Perdue" }
end
