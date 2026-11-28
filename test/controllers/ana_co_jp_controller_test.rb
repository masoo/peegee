require "test_helper"

class AnaCoJpControllerTest < ActionDispatch::IntegrationTest
  test "json response includes guesses_log10 and score" do
    get ana_co_jp_path(format: :json)

    assert_response :success
    assert_equal "application/json", response.media_type
    body = JSON.parse(response.body)
    assert body["password"].present?
    assert body.key?("guesses_log10")
    assert body.key?("score")
    assert_not body.key?("entropy")
  end

  test "text response includes guesses_log10 label" do
    get ana_co_jp_path

    assert_response :success
    assert_equal "text/plain", response.media_type
    assert_match(/guesses_log10:/, response.body)
    assert_no_match(/entropy:/, response.body)
  end

  test "generated password satisfies ANA web password policy" do
    password = Www::AnaCoJp.new.create

    assert_equal 16, password.length
    assert_includes 8..16, password.length
    assert_match(/\A[A-Za-z0-9]+\z/, password, "must consist of half-width letters and numbers only")
    assert_match(/[A-Za-z]/, password, "must include a letter")
    assert_match(/[0-9]/, password, "must include a number")
  end
end
