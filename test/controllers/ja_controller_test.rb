require "test_helper"

class JaControllerTest < ActionDispatch::IntegrationTest
  test "tells that passwords are generated on the server" do
    get ja_index_path

    assert_response :success
    assert_select ".chip", text: /サーバーで生成/
    assert_no_match(/ブラウザの中だけ|どこにも送信されません/, response.body)
  end
end
