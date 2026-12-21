require "test_helper"

class TopControllerTest < ActionDispatch::IntegrationTest
  test "tells that passwords are generated on the server" do
    get root_path

    assert_response :success
    assert_select ".chip", text: /Generated on our server/
    assert_no_match(/in your browser|never sent/i, response.body)
  end

  test "lists the MCP tools that the server provides" do
    get root_path

    assert_equal McpController::TOOLS.map(&:name).sort, css_select(".tools-list .name").map(&:text).sort
  end
end
