require "test_helper"

class McpControllerTest < ActionDispatch::IntegrationTest
  setup do
    host! "localhost"
  end

  test "initialize returns server info" do
    post_rpc "initialize", protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "test", version: "1.0" }

    assert_response :success
    assert_equal "peegee", rpc_result["serverInfo"]["name"]
  end

  test "tools/list keeps the class names as tool names" do
    post_rpc "tools/list"

    assert_response :success
    names = rpc_result["tools"].map { |tool| tool["name"] }
    assert_equal %w[PasswordGeneratorTool HiraganaPasswordTool PasswordStrengthTool SiteSpecificPasswordTool].sort, names.sort
  end

  test "tools/call returns the result as text and structured content" do
    post_rpc "tools/call", name: "PasswordGeneratorTool", arguments: { length: 16 }

    assert_response :success
    assert_not rpc_result["isError"]
    assert_equal 16, rpc_result["structuredContent"]["length"]
    assert_equal rpc_result["structuredContent"], JSON.parse(rpc_result["content"].first["text"])
  end

  test "tools/call reports an unknown site as a tool error" do
    post_rpc "tools/call", name: "SiteSpecificPasswordTool", arguments: { site: "example.com" }

    assert_response :success
    assert rpc_result["isError"]
    assert_match(/Unknown site/, rpc_result["structuredContent"]["error"])
  end

  test "tools/call rejects arguments that do not match the input schema" do
    post_rpc "tools/call", name: "HiraganaPasswordTool", arguments: { length: "long" }

    assert_response :success
    assert rpc_result["isError"]
  end

  test "resources/read returns the password configuration" do
    post_rpc "resources/read", uri: "password/configuration"

    assert_response :success
    content = rpc_result["contents"].first
    assert_equal "application/json", content["mimeType"]
    assert_equal 32, JSON.parse(content["text"])["general_options"]["default_length"]
  end

  test "rejects requests to an unknown host" do
    host! "evil.example"
    post_rpc "tools/list"

    assert_response :forbidden
  end

  private

  def post_rpc(method, **params)
    post "/mcp",
      params: { jsonrpc: "2.0", id: 1, method: method, params: params }.to_json,
      headers: { "Content-Type" => "application/json", "Accept" => "application/json, text/event-stream" }
  end

  def rpc_result
    JSON.parse(response.body).fetch("result")
  end
end
