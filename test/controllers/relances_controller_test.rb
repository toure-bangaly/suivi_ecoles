require "test_helper"

class RelancesControllerTest < ActionDispatch::IntegrationTest
  setup do
    post login_path, params: { num: membres(:one).num, password: "1234" }
  end

  test "create ajoute une relance à l'école" do
    ecole = ecoles(:one)

    assert_difference("Relance.count", 1) do
      post ecole_relances_path(ecole), params: {
        relance: { date_prevue: Date.today, raison: "Rappel test" }
      }
    end

    assert_redirected_to ecole_path(ecole)
    relance = Relance.last
    assert_equal ecole.id, relance.ecole_id
    assert_equal "à relancer", relance.etat
    assert_not_nil relance.membre_id
  end
   test "update marque la relance faite" do
    ecole = ecoles(:one)
    relance = relances(:one)

    patch ecole_relance_path(ecole, relance)

    assert_redirected_to ecole_path(ecole)
    relance.reload
    assert_equal "faite", relance.etat
    assert_equal Date.today, relance.date_faite
  end
end