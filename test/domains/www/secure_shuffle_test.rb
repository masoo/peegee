require "test_helper"

class SecureShuffleTest < ActiveSupport::TestCase
  GENERATORS = [
    Www::AnaCoJp, Www::JalCoJp, Www::KuronekoyamatoCoJp, Www::NenkinGoJp,
    Www::RakutenBankCoJp, Www::SbisecCoJp, Www::SmartExJp, Www::AirdoJp,
    Www::BkMufgJp,
    Www::JibunbankCoJp,
    Www::SonybankJp,
    Www::BankDaiwaCoJp,
    Www::FujidreamCoJp,
    Www::SmbcCardCom,
    Www::JpBankJapanpostJp,
    Www::FlypeachCom,
    Www::LawsonbankJp,
    Www::ResonabankCoJp,
    Www::MizuhobankCoJp,
    Www::AeonbankCoJp,
    Www::StarflyerJp,
    Www::YahooCoJp,
    Www::SevenbankCoJp
  ].freeze

  # Ruby's default random number generator is predictable, so generators must not draw from it.
  test "site-specific generators do not use the default random number generator" do
    GENERATORS.each do |generator|
      Random.srand(42)
      expected = Random.rand
      Random.srand(42)
      generator.new.create

      assert_equal expected, Random.rand, "#{generator} uses the default random number generator"
    end
  ensure
    Random.srand
  end
end
