# Limits requests per client IP.
module ClientRateLimiting
  extend ActiveSupport::Concern

  # Production runs a single Puma process on one machine, so an in-process store is enough.
  # It is separate from Rails.cache to work the same way in every environment.
  STORE = ActiveSupport::Cache::MemoryStore.new(size: 8.megabytes)

  # https://www.cloudflare.com/ips/
  # If this list gets outdated, clients behind an unlisted range share the limit of their Cloudflare edge.
  CLOUDFLARE_RANGES = %w[
    173.245.48.0/20 103.21.244.0/22 103.22.200.0/22 103.31.4.0/22 141.101.64.0/18
    108.162.192.0/18 190.93.240.0/20 188.114.96.0/20 197.234.240.0/22 198.41.128.0/17
    162.158.0.0/15 104.16.0.0/13 104.24.0.0/14 172.64.0.0/13 131.0.72.0/22
    2400:cb00::/32 2606:4700::/32 2803:f800::/32 2405:b500::/32 2405:8100::/32
    2a06:98c0::/29 2c0f:f248::/32
  ].map { |range| IPAddr.new(range) }.freeze

  class_methods do
    def limit_client_requests(to:, within:, scope:, **options)
      rate_limit to: to, within: within, by: -> { client_rate_limit_key }, store: STORE, scope: scope, **options
    end
  end

  private

  # Fly.io sets Fly-Client-IP to the peer that connected to it, which is a Cloudflare edge for the custom domain.
  # CF-Connecting-IP can be forged by connecting to Fly.io directly, so it is used only when the peer is Cloudflare.
  def client_rate_limit_key
    peer = parse_ip(request.headers["Fly-Client-IP"]) || parse_ip(request.remote_ip)
    client = parse_ip(request.headers["CF-Connecting-IP"]) if peer && CLOUDFLARE_RANGES.any? { |range| range.include?(peer) }
    ip = client || peer
    return "unknown" unless ip

    # A single IPv6 client usually owns a whole /64.
    ip.ipv6? ? "#{ip.mask(64)}/64" : ip.to_s
  end

  def parse_ip(value)
    IPAddr.new(value).native if value.present?
  rescue IPAddr::Error
    nil
  end
end
