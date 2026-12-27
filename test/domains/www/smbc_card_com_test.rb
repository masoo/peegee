require "test_helper"

class Www::SmbcCardComTest < ActiveSupport::TestCase
  test "generated password satisfies Vpass password policy" do
    100.times do
      password = Www::SmbcCardCom.new.create

      assert_equal 20, password.length
      assert_includes 6..20, password.length
      assert_match(/[A-Z]/, password, "must include an uppercase letter")
      assert_match(/[a-z]/, password, "must include a lowercase letter")
      assert_match(/[0-9]/, password, "must include a number")
    end
  end

  test "generated password only uses allowed characters" do
    password = Www::SmbcCardCom.new.create
    allowed = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS

    assert_empty(password.chars - allowed, "password contains a disallowed character")
  end

  test "requirements describe the length limits" do
    generator = Www::SmbcCardCom.new
    generator.create
    length = generator.requirements[:length]

    assert_equal 6, length[:min]
    assert_equal 20, length[:max]
    assert_equal 20, length[:current]
  end
end
