require "test_helper"
require "open3"

# config.hosts is only set in production, so this boots the app there and
# sends requests through the real middleware stack.
class ProductionHostAuthorizationTest < ActiveSupport::TestCase
  SCRIPT = <<~RUBY
    statuses = JSON.parse(ARGV.first).map do |host, path|
      Rack::MockRequest.new(Rails.application).get(path, "HTTP_HOST" => host).status
    end
    puts "STATUSES=\#{statuses.to_json}"
  RUBY

  test "production only serves known hosts, except for the health check" do
    # Hosts accepted by the MCP endpoint must not be blocked before reaching it.
    expected = McpController::ALLOWED_HOSTS.to_h { |host| [ [ host, "/g.json" ], 200 ] }.merge(
      [ "evil.example", "/g.json" ] => 403,
      [ "peegee.masoo.dev.evil.example", "/g.json" ] => 403,
      [ "172.19.0.2:8080", "/g.json" ] => 403,
      [ "172.19.0.2:8080", "/up" ] => 200
    )

    assert_equal expected, expected.keys.zip(production_statuses(expected.keys)).to_h
  end

  private

  def production_statuses(requests)
    output, status = Open3.capture2e(
      { "RAILS_ENV" => "production", "SECRET_KEY_BASE_DUMMY" => "1", "RAILS_LOG_LEVEL" => "fatal" },
      Rails.root.join("bin/rails").to_s, "runner", SCRIPT, requests.to_json,
      chdir: Rails.root.to_s
    )
    assert status.success?, output

    JSON.parse(output[/^STATUSES=(.*)$/, 1])
  end
end
