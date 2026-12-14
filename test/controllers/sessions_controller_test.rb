require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "connexion réussie avec num et code" do
    post login_path, params: { num: membres(:one).num, password: "1234" }

    assert_redirected_to ecoles_path
    get ecoles_path
    assert_response :success
  end

  test "connexion refusée avec un mauvais code" do
    post login_path, params: { num: membres(:one).num, password: "9999" }

    assert_response :unprocessable_entity
    get ecoles_path
    assert_redirected_to login_path
  end

  test "déconnexion efface la session" do
    post login_path, params: { num: membres(:one).num, password: "1234" }
    get ecoles_path
    assert_response :success

    delete logout_path
    assert_redirected_to login_path

    get ecoles_path
    assert_redirected_to login_path
  end

  test "accès refusé sans connexion" do
    get ecoles_path

    assert_redirected_to login_path
  end
end
