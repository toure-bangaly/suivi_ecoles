require "test_helper"

class EcoleTest < ActiveSupport::TestCase
   setup do
    @membre = Membre.create!(nom: "Test", prenom: "Jury", role: "terrain", num: "0102030499", password: "1234", password_confirmation: "1234")
    @ecole = Ecole.create!(nom: "Lycée A", ville: "Korhogo", etape: "Prospect")
  end
  test "relance échue quand la date est passée" do
    @ecole.relances.create!(date_prevue: Date.today - 1, raison: "Rappel", etat: "à relancer", membre: @membre)
    assert @ecole.relance_echue?
  end

  test "relance prévue aujourd'hui est  échue" do
    @ecole.relances.create!(date_prevue: Date.today, raison: "Rappel", etat: "à relancer", membre: @membre)
    assert @ecole.relance_echue?
  end
     test "relance faite n'est pas échue" do
    @ecole.relances.create!(date_prevue: Date.today - 1, raison: "Rappel", etat: "faite", date_faite: Date.today, membre: @membre)
    refute @ecole.relance_echue?
  end
       test "perte d'usage après plus de 30 jours" do
    @ecole.echanges.create!(type_echan: "Appel", resultat: "Neutre", date: Date.today - 31, membre: @membre)
    assert @ecole.perte_usage?
  end
     
  test "perte d'usage pas déclenchée à exactement 30 jours" do
    @ecole.echanges.create!(type_echan: "Appel", resultat: "Neutre", date: Date.today - 30, membre: @membre)
    refute @ecole.perte_usage?
  end
    test "pas de perte d'usage sans échange" do
    refute @ecole.perte_usage?
  end
     test "démo sans suite après plus de 7 jours" do
    @ecole.update!(etape: "Démo faite")
    @ecole.echanges.create!(type_echan: "Démo", resultat: "Neutre", date: Date.today - 8, membre: @membre)
    assert @ecole.demo_sans_suite?
  end
    test "démo avec suite si échange récent" do
    @ecole.update!(etape: "Démo faite")
    @ecole.echanges.create!(type_echan: "Démo", resultat: "Neutre", date: Date.today - 3, membre: @membre)
    refute @ecole.demo_sans_suite?
  end
     test "abonnee sans démarrage après plus de 14 jours" do
    @ecole.update!(etape: "Abonnée")
    @ecole.echanges.create!(type_echan: "Appel", resultat: "Neutre", date: Date.today - 15, membre: @membre)
    assert @ecole.abonnee_sans_demarrage?
  end
  test "abonnee démarrée si échange récent" do
    @ecole.update!(etape: "Abonnée")
    @ecole.echanges.create!(type_echan: "Appel", resultat: "Neutre", date: Date.today - 2, membre: @membre)
    refute @ecole.abonnee_sans_demarrage?
  end
  test "abonnee ancienne sans échange est signalée" do
    @ecole.update!(etape: "Abonnée")
    @ecole.update!(inscrite_le: Date.today - 15)
    assert @ecole.abonnee_sans_demarrage?
  end
  test "abonnee récente sans échange n'est pas signalée" do
    @ecole.update!(etape: "Abonnée", inscrite_le: Date.today)
    refute @ecole.abonnee_sans_demarrage?
  end
  test "perdue sans motif est invalide" do
    ecole = Ecole.new(nom: "Lycée B", ville: "Abidjan", etape: "Perdue")
    refute ecole.valid?
  end

  test "perdue avec motif est valide" do
    ecole = Ecole.new(nom: "Lycée B", ville: "Abidjan", etape: "Perdue", motif_perte: "Fermée")
    assert ecole.valid?
  end
end
