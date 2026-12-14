require "test_helper"

class EcolesControllerTest < ActionDispatch::IntegrationTest
  setup do
      post login_path, params: { num: membres(:one).num, password: "1234" }
  end
  test "terrain ne peut pas modifier ecole d'un autre " do
      patch ecole_url(ecoles(:two)), params: { ecole: { nom: "pirate"} }
      assert_response :not_found
  end
  test "admin peut modifier n'importe quelle école" do
      post login_path, params: { num: membres(:two).num, password: "1234" }
      patch ecole_url(ecoles(:one)), params: { ecole: { nom: "ok", ville: "konakry", etape: "Prospect" } }
      assert_redirected_to ecole_url(ecoles(:one))
  end
end