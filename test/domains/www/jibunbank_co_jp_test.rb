require "test_helper"

class Www::JibunbankCoJpTest < ActiveSupport::TestCase
  test "generated password satisfies au Jibun Bank password policy" do
    100.times do
      password = Www::JibunbankCoJp.new.create
      symbols = Regexp.escape(Www::JibunbankCoJp::JIBUNBANK_SYMBOLS.join)

      assert_equal 16, password.length
      assert_includes 6..16, password.length
      assert_match(/[A-Z]/, password, "must include an uppercase letter")
      assert_match(/[a-z]/, password, "must include a lowercase letter")
      assert_match(/[0-9]/, password, "must include a number")
      assert_match(/[#{symbols}]/, password, "must include a symbol")
    end
  end

  test "generated password only uses allowed characters" do
    password = Www::JibunbankCoJp.new.create
    allowed = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      Www::JibunbankCoJp::JIBUNBANK_SYMBOLS

    assert_empty(password.chars - allowed, "password contains a disallowed character")
  end

  test "requirements describe the length limits" do
    generator = Www::JibunbankCoJp.new
    generator.create
    length = generator.requirements[:length]

    assert_equal 6, length[:min]
    assert_equal 16, length[:max]
    assert_equal 16, length[:current]
  end
end
