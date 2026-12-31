require "test_helper"

class PasswordCachingTest < ActionDispatch::IntegrationTest
  PATHS = %w[
    /g /japanese_secret_questions /ana.co.jp /jal.co.jp /kuronekoyamato.co.jp
    /nenkin.go.jp /rakuten-bank.co.jp /sbisec.co.jp /smart-ex.jp /airdo.jp
    /bk.mufg.jp
    /jibunbank.co.jp
    /sonybank.jp
    /bank-daiwa.co.jp
    /fujidream.co.jp
    /smbc-card.com
    /jp-bank.japanpost.jp
    /flypeach.com
    /lawsonbank.jp
    /resonabank.co.jp
    /mizuhobank.co.jp
    /aeonbank.co.jp
    /starflyer.jp
    /yahoo.co.jp
    /sevenbank.co.jp
  ].freeze

  test "password responses are not stored in caches" do
    PATHS.product(%w[.json .txt]).each do |path, format|
      get "#{path}#{format}"

      assert_response :success
      assert_equal "no-store", response.headers["Cache-Control"], "#{path}#{format}"
    end
  end
end
