require "test_helper"

class Www::JpBankJapanpostJpTest < ActiveSupport::TestCase
  test "generated password satisfies Japan Post Bank password policy" do
    100.times do
      password = Www::JpBankJapanpostJp.new.create

      assert_equal 12, password.length
      assert_includes 8..12, password.length
      assert_match(/[A-Z]/, password, "must include an uppercase letter")
      assert_match(/[a-z]/, password, "must include a lowercase letter")
      assert_match(/[0-9]/, password, "must include a number")
    end
  end

  test "generated password only uses allowed characters" do
    password = Www::JpBankJapanpostJp.new.create
    allowed = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS

    assert_empty(password.chars - allowed, "password contains a disallowed character")
  end

  test "requirements describe the length limits" do
    generator = Www::JpBankJapanpostJp.new
    generator.create
    length = generator.requirements[:length]

    assert_equal 8, length[:min]
    assert_equal 12, length[:max]
    assert_equal 12, length[:current]
  end
end
