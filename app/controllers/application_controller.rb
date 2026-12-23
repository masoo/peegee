# This controller is the base controller for the entire application.
class ApplicationController < ActionController::Base
  include ClientRateLimiting

  # The top page alone sends 12 requests (itself, the main generator and 10 site-specific ones).
  limit_client_requests to: 120, within: 1.minute, scope: "web"

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern
  allow_browser versions: :modern, block: :render_unsupported_browser

  private

  # Same as the default of allow_browser, except that the static page may use its inline <style>.
  def render_unsupported_browser
    request.content_security_policy = current_content_security_policy.tap { |policy| policy.style_src :self, :unsafe_inline }
    render file: Rails.root.join("public/406-unsupported-browser.html"), layout: false, status: :not_acceptable
  end

  # Renders password response in different formats based on request type.
  def render_password_response
    # Keep generated passwords out of browser and proxy caches.
    no_store

    respond_to do |format|
      format.json do
        render layout: false, formats: [ :json ], content_type: "application/json"
      end
      format.any do
        render layout: false, formats: [ :text ], content_type: "text/plain"
      end
    end
  end
end
