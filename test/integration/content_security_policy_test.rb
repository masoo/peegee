require "test_helper"

class ContentSecurityPolicyTest < ActionDispatch::IntegrationTest
  OLD_BROWSER = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/100.0.0.0 Safari/537.36"

  test "pages only allow our own scripts and styles" do
    [ root_path, ja_index_path ].each do |path|
      get path

      assert_response :success
      assert_no_match(/unsafe/, response.headers["Content-Security-Policy"])
      assert_equal [ "'self'" ], directives["style-src"]
      assert_equal [ "'self'" ], directives["script-src"].grep_v(/\A'nonce-/)
      assert_empty css_select("[style], style"), path
    end
  end

  test "inline scripts carry the nonce of the response" do
    nonces = Array.new(2) do
      get root_path

      nonce = directives["script-src"].join(" ")[/'nonce-([^']+)'/, 1]
      assert_predicate nonce, :present?
      inline_scripts = css_select("script:not([src])")
      assert_not_empty inline_scripts
      assert_equal [ nonce ], inline_scripts.map { |script| script["nonce"] }.uniq
      nonce
    end

    assert_not_equal(*nonces)
  end

  test "the unsupported browser page keeps its inline styles" do
    get root_path, headers: { "User-Agent" => OLD_BROWSER }

    assert_response :not_acceptable
    assert_equal [ "'self'", "'unsafe-inline'" ], directives["style-src"]

    # The relaxed policy must not leak into other responses.
    get root_path
    assert_equal [ "'self'" ], directives["style-src"]
  end

  private

  def directives
    response.headers["Content-Security-Policy"].split(";").to_h do |directive|
      name, *values = directive.split
      [ name, values ]
    end
  end
end
