require "test_helper"

class TopControllerTest < ActionDispatch::IntegrationTest
  test "tells that passwords are generated on the server" do
    get root_path

    assert_response :success
    assert_select ".chip", text: /Generated on our server/
    assert_no_match(/in your browser|never sent/i, response.body)
  end
end
