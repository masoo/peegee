require "test_helper"

class Www::LawsonbankJpTest < ActiveSupport::TestCase
  test "generated password satisfies Lawson Bank password policy" do
    100.times do
      password = Www::LawsonbankJp.new.create
      symbols = Regexp.escape(Www::LawsonbankJp::LAWSONBANK_SYMBOLS.join)

      assert_equal 32, password.length
      assert_includes 12..32, password.length
      assert_match(/[A-Z]/, password, "must include an uppercase letter")
      assert_match(/[a-z]/, password, "must include a lowercase letter")
      assert_match(/[0-9]/, password, "must include a number")
      assert_match(/[#{symbols}]/, password, "must include a symbol")
    end
  end

  test "generated password only uses allowed characters" do
    password = Www::LawsonbankJp.new.create
    allowed = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      Www::LawsonbankJp::LAWSONBANK_SYMBOLS

    assert_empty(password.chars - allowed, "password contains a disallowed character")
  end

  test "requirements describe the length limits" do
    generator = Www::LawsonbankJp.new
    generator.create
    length = generator.requirements[:length]

    assert_equal 12, length[:min]
    assert_equal 32, length[:max]
    assert_equal 32, length[:current]
  end
end
