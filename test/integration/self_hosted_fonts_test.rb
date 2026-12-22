require "test_helper"

class SelfHostedFontsTest < ActionDispatch::IntegrationTest
  test "pages load no stylesheets, scripts or fonts from other hosts" do
    [ root_path, ja_index_path ].each do |path|
      get path

      assert_response :success
      urls = css_select("head link[href]").map { |link| link["href"] } + css_select("script[src]").map { |script| script["src"] }
      assert_empty urls.grep_v(%r{\A/(?!/)}), path
    end
  end

  test "font files referenced by the stylesheet are served" do
    get root_path
    get css_select("link[href*='/fonts-']").first["href"]
    assert_response :success

    urls = response.body.scan(/url\("([^"]+)"\)/).flatten
    assert_equal 2, urls.size
    urls.each do |url|
      get url

      assert_response :success, url
      assert_equal "font/woff2", response.media_type
    end
  end
end
