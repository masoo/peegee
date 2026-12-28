require "test_helper"

class PasswordToolsTest < ActiveSupport::TestCase
  test "PasswordGeneratorTool returns guesses_log10 and score instead of entropy" do
    result = PasswordGeneratorTool.new.call(length: 16)

    assert result[:password].present?
    assert_kind_of Numeric, result[:guesses_log10]
    assert_includes 0..4, result[:score]
    assert_not result.key?(:entropy)
  end

  test "HiraganaPasswordTool returns guesses_log10 and score" do
    result = HiraganaPasswordTool.new.call(length: 16)

    assert result[:password].present?
    assert_kind_of Numeric, result[:guesses_log10]
    assert_includes 0..4, result[:score]
    assert_not result.key?(:entropy)
  end

  test "SiteSpecificPasswordTool returns guesses_log10 and score" do
    result = SiteSpecificPasswordTool.new.call(site: "sbisec")

    assert result[:password].present?
    assert_kind_of Numeric, result[:guesses_log10]
    assert_includes 0..4, result[:score]
    assert_not result.key?(:entropy)
  end

  test "SiteSpecificPasswordTool generates an ANA web password" do
    result = SiteSpecificPasswordTool.new.call(site: "ana")

    assert_equal "ANA Mileage Club", result[:site]
    assert_match(/\A[A-Za-z0-9]{16}\z/, result[:password])
    assert_equal 16, result[:requirements][:length][:max]
  end

  test "SiteSpecificPasswordTool lists ana in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "ana"
  end

  test "SiteSpecificPasswordTool generates a password for My AIRDO" do
    result = SiteSpecificPasswordTool.new.call(site: "airdo")

    assert_equal "My AIRDO", result[:site]
    assert_equal 20, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists airdo in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "airdo"
  end

  test "SiteSpecificPasswordTool generates a password for MUFG Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "mufg_bank")

    assert_equal "MUFG Bank", result[:site]
    assert_equal 16, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists mufg_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "mufg_bank"
  end

  test "SiteSpecificPasswordTool generates a password for au Jibun Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "au_jibun_bank")

    assert_equal "au Jibun Bank", result[:site]
    assert_equal 16, result[:password].length
    assert_equal 6, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists au_jibun_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "au_jibun_bank"
  end

  test "SiteSpecificPasswordTool generates a password for Sony Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "sony_bank")

    assert_equal "Sony Bank", result[:site]
    assert_equal 32, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists sony_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "sony_bank"
  end

  test "SiteSpecificPasswordTool generates a password for Daiwa Next Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "daiwa_next_bank")

    assert_equal "Daiwa Next Bank", result[:site]
    assert_equal 10, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists daiwa_next_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "daiwa_next_bank"
  end

  test "SiteSpecificPasswordTool generates a password for FDA Members" do
    result = SiteSpecificPasswordTool.new.call(site: "fda")

    assert_equal "FDA Members", result[:site]
    assert_equal 16, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists fda in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "fda"
  end

  test "SiteSpecificPasswordTool generates a password for Vpass" do
    result = SiteSpecificPasswordTool.new.call(site: "vpass")

    assert_equal "Vpass", result[:site]
    assert_equal 20, result[:password].length
    assert_equal 6, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists vpass in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "vpass"
  end

  test "SiteSpecificPasswordTool generates a password for Japan Post Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "yucho_bank")

    assert_equal "Japan Post Bank", result[:site]
    assert_equal 12, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists yucho_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "yucho_bank"
  end

  test "SiteSpecificPasswordTool generates a password for Peach" do
    result = SiteSpecificPasswordTool.new.call(site: "peach")

    assert_equal "Peach", result[:site]
    assert_equal 32, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists peach in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "peach"
  end

  test "SiteSpecificPasswordTool generates a password for Lawson Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "lawson_bank")

    assert_equal "Lawson Bank", result[:site]
    assert_equal 32, result[:password].length
    assert_equal 12, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists lawson_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "lawson_bank"
  end

  test "SiteSpecificPasswordTool generates a password for Resona Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "resona_bank")

    assert_equal "Resona Bank", result[:site]
    assert_equal 12, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists resona_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "resona_bank"
  end

  test "SiteSpecificPasswordTool generates a password for Mizuho Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "mizuho_bank")

    assert_equal "Mizuho Bank", result[:site]
    assert_equal 32, result[:password].length
    assert_equal 6, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists mizuho_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "mizuho_bank"
  end

  test "SiteSpecificPasswordTool generates a password for AEON Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "aeon_bank")

    assert_equal "AEON Bank", result[:site]
    assert_equal 12, result[:password].length
    assert_equal 6, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists aeon_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "aeon_bank"
  end

  test "SiteSpecificPasswordTool generates a password for STAR LINK" do
    result = SiteSpecificPasswordTool.new.call(site: "star_flyer")

    assert_equal "STAR LINK", result[:site]
    assert_equal 16, result[:password].length
    assert_equal 8, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists star_flyer in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "star_flyer"
  end

  test "SiteSpecificPasswordTool generates a password for Yahoo! JAPAN" do
    result = SiteSpecificPasswordTool.new.call(site: "yahoo_japan")

    assert_equal "Yahoo! JAPAN", result[:site]
    assert_equal 32, result[:password].length
    assert_equal 15, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists yahoo_japan in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "yahoo_japan"
  end

  test "SiteSpecificPasswordTool generates a password for Seven Bank" do
    result = SiteSpecificPasswordTool.new.call(site: "seven_bank")

    assert_equal "Seven Bank", result[:site]
    assert_equal 32, result[:password].length
    assert_equal 6, result[:requirements][:length][:min]
  end

  test "SiteSpecificPasswordTool lists seven_bank in available sites" do
    result = SiteSpecificPasswordTool.new.call(site: "unknown")

    assert_includes result[:available_sites], "seven_bank"
  end

  test "PasswordStrengthTool evaluates a given password with guesses_log10" do
    result = PasswordStrengthTool.new.call(password: "correct horse battery staple")

    assert_equal 28, result[:password_length]
    assert_kind_of Numeric, result[:guesses_log10]
    assert_includes 0..4, result[:score]
    assert_not result.key?(:entropy)
  end
end
