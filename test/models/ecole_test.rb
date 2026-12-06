require "test_helper"

class EcoleTest < ActiveSupport::TestCase
   setup do
    @membre = Membre.create!(nom: "Test", prenom: "Jury", role: "terrain", num: "0102")
    @ecole = Ecole.create!(nom: "Lycée A", ville: "Korhogo", etape: "Prospect")
  end
  test "relance échue quand la date est passée" do
    @ecole.relances.create!(date_prevue: Date.today - 1, raison: "Rappel", etat: "à relancer", membre: @membre)
    assert @ecole.relance_echue?
  end

  test "relance prévue aujourd'hui n'est pas échue" do
    @ecole.relances.create!(date_prevue: Date.today, raison: "Rappel", etat: "à relancer", membre: @membre)
    refute @ecole.relance_echue?
  end
     test "relance faite n'est pas échue" do
    @ecole.relances.create!(date_prevue: Date.today - 1, raison: "Rappel", etat: "faite", date_faite: Date.today, membre: @membre)
    refute @ecole.relance_echue?
  end
       test "perte d'usage après plus de 30 jours" do
    @ecole.echanges.create!(type_echan: "appel", date: Date.today - 31, membre: @membre)
    assert @ecole.perte_usage?
  end
     
  test "perte d'usage pas déclenchée à exactement 30 jours" do
    @ecole.echanges.create!(type_echan: "appel", date: Date.today - 30, membre: @membre)
    refute @ecole.perte_usage?
  end
    test "pas de perte d'usage sans échange" do
    refute @ecole.perte_usage?
  end
     test "démo sans suite après plus de 7 jours" do
    @ecole.update!(etape: "Démo faite")
    @ecole.echanges.create!(type_echan: "démo", date: Date.today - 8, membre: @membre)
    assert @ecole.demo_sans_suite?
  end
    test "démo avec suite si échange récent" do
    @ecole.update!(etape: "Démo faite")
    @ecole.echanges.create!(type_echan: "démo", date: Date.today - 3, membre: @membre)
    refute @ecole.demo_sans_suite?
  end
     test "inscrite sans démarrage après plus de 14 jours" do
    @ecole.update!(etape: "Inscrite")
    @ecole.echanges.create!(type_echan: "appel", date: Date.today - 15, membre: @membre)
    assert @ecole.inscrite_sans_demarrage?
  end
  test "inscrite démarrée si échange récent" do
    @ecole.update!(etape: "Inscrite")
    @ecole.echanges.create!(type_echan: "appel", date: Date.today - 2, membre: @membre)
    refute @ecole.inscrite_sans_demarrage?
  end
end
