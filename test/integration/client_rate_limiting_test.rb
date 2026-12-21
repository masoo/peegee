require "test_helper"

class ClientRateLimitingTest < ActionDispatch::IntegrationTest
  WEB_LIMIT = 120
  MCP_LIMIT = 60
  CLOUDFLARE_EDGE = "172.64.0.1"

  test "limits web requests across controllers" do
    exhaust_web_limit

    get "/ana.co.jp.json"
    assert_response :too_many_requests
  end

  test "accepts requests again after a minute" do
    freeze_time do
      exhaust_web_limit
      get "/ja"
      assert_response :too_many_requests

      travel 61.seconds
      get "/ja"
      assert_response :success
    end
  end

  test "limits MCP requests separately from the web" do
    host! "localhost"
    MCP_LIMIT.times { post_tools_list }
    assert_response :success

    post_tools_list
    assert_response :too_many_requests

    get "/ja"
    assert_response :success
  end

  test "does not limit the health check" do
    exhaust_web_limit

    get "/up"
    assert_response :success
  end

  test "counts clients behind Cloudflare separately" do
    exhaust_web_limit("Fly-Client-IP" => CLOUDFLARE_EDGE, "CF-Connecting-IP" => "203.0.113.1")

    get "/ja", headers: { "Fly-Client-IP" => CLOUDFLARE_EDGE, "CF-Connecting-IP" => "203.0.113.1" }
    assert_response :too_many_requests

    get "/ja", headers: { "Fly-Client-IP" => CLOUDFLARE_EDGE, "CF-Connecting-IP" => "203.0.113.2" }
    assert_response :success
  end

  test "ignores a forged CF-Connecting-IP when the peer is not Cloudflare" do
    exhaust_web_limit("Fly-Client-IP" => "198.51.100.1", "CF-Connecting-IP" => "203.0.113.1")

    get "/ja", headers: { "Fly-Client-IP" => "198.51.100.1", "CF-Connecting-IP" => "203.0.113.2" }
    assert_response :too_many_requests
  end

  test "counts IPv6 clients by /64" do
    exhaust_web_limit("Fly-Client-IP" => "2001:db8:0:1::1")

    get "/ja", headers: { "Fly-Client-IP" => "2001:db8:0:1::2" }
    assert_response :too_many_requests

    get "/ja", headers: { "Fly-Client-IP" => "2001:db8:0:2::1" }
    assert_response :success
  end

  test "falls back to the peer when CF-Connecting-IP is invalid" do
    get "/ja", headers: { "Fly-Client-IP" => CLOUDFLARE_EDGE, "CF-Connecting-IP" => "invalid" }

    assert_response :success
  end

  private

  def exhaust_web_limit(headers = {})
    WEB_LIMIT.times { get "/ja", headers: headers }
    assert_response :success
  end

  def post_tools_list
    post "/mcp",
      params: { jsonrpc: "2.0", id: 1, method: "tools/list" }.to_json,
      headers: { "Content-Type" => "application/json", "Accept" => "application/json, text/event-stream" }
  end
end
