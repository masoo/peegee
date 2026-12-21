# MCP server endpoint (Streamable HTTP).
# Builds the server per request in stateless mode, since Peegee keeps no session state.
class McpController < ActionController::API
  include ClientRateLimiting

  limit_client_requests to: 60, within: 1.minute, scope: "mcp"

  TOOLS = [
    PasswordGeneratorTool,
    HiraganaPasswordTool,
    PasswordStrengthTool,
    SiteSpecificPasswordTool
  ].freeze

  RESOURCES = [
    PasswordConfigurationResource
  ].freeze

  # Host values accepted by the DNS rebinding protection, in addition to loopback hosts.
  ALLOWED_HOSTS = [
    "peegee.masoo.dev",
    "peegee-prd.fly.dev"
  ].freeze

  def handle
    server = MCP::Server.new(
      name: "peegee",
      version: "1.0.0",
      tools: TOOLS,
      resources: RESOURCES
    )
    transport = MCP::Server::Transports::StreamableHTTPTransport.new(
      server,
      stateless: true,
      enable_json_response: true,
      serve_subscriptions_listen: false,
      allowed_hosts: ALLOWED_HOSTS
    )

    status, headers, body = transport.handle_request(request)
    response.headers.merge!(headers)
    self.status = status
    self.response_body = body
  end
end
