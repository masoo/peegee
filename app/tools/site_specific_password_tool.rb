# frozen_string_literal: true

class SiteSpecificPasswordTool < ApplicationTool
  description "Generate passwords for specific Japanese websites with their requirements"

  input_schema(
    properties: {
      site: { type: "string", minLength: 1, description: "Site name: sbi_securities, nenkinnet, kuroneko_members, smart_ex, rakuten_bank, jal, ana, airdo, mufg_bank, au_jibun_bank, sony_bank, daiwa_next_bank, fda, vpass, yucho_bank, peach, lawson_bank, resona_bank, mizuho_bank, aeon_bank, star_flyer, yahoo_japan, seven_bank" }
    },
    required: [ "site" ]
  )

  def call(site:)
    case site.downcase
    when "sbi_securities", "sbisec"
      generate_password(generator: Www::SbisecCoJp.new, site: "SBI Securities")
    when "nenkinnet", "nenkin"
      generate_password(generator: Www::NenkinGoJp.new, site: "Nenkin Net")
    when "kuroneko_members", "kuroneko"
      generate_password(generator: Www::KuronekoyamatoCoJp.new, site: "Kuroneko Members")
    when "smart_ex", "smartex"
      generate_password(generator: Www::SmartExJp.new, site: "Smart EX")
    when "rakuten_bank"
      generate_password(generator: Www::RakutenBankCoJp.new, site: "Rakuten Bank")
    when "jal", "jal_mileage_bank", "jmb"
      generate_password(generator: Www::JalCoJp.new, site: "JAL Mileage Bank")
    when "ana", "ana_mileage_club", "amc"
      generate_password(generator: Www::AnaCoJp.new, site: "ANA Mileage Club")
    when "airdo", "my_airdo"
      generate_password(generator: Www::AirdoJp.new, site: "My AIRDO")
    when "mufg_bank", "mufg", "mufg_direct"
      generate_password(generator: Www::BkMufgJp.new, site: "MUFG Bank")
    when "au_jibun_bank", "jibun_bank", "jibunbank"
      generate_password(generator: Www::JibunbankCoJp.new, site: "au Jibun Bank")
    when "sony_bank", "sonybank", "moneykit"
      generate_password(generator: Www::SonybankJp.new, site: "Sony Bank")
    when "daiwa_next_bank", "daiwa_next", "bank_daiwa"
      generate_password(generator: Www::BankDaiwaCoJp.new, site: "Daiwa Next Bank")
    when "fda", "fda_members", "fuji_dream_airlines"
      generate_password(generator: Www::FujidreamCoJp.new, site: "FDA Members")
    when "vpass", "smbc_card"
      generate_password(generator: Www::SmbcCardCom.new, site: "Vpass")
    when "yucho_bank", "yucho", "yucho_direct", "japan_post_bank"
      generate_password(generator: Www::JpBankJapanpostJp.new, site: "Japan Post Bank")
    when "peach", "peach_aviation", "flypeach"
      generate_password(generator: Www::FlypeachCom.new, site: "Peach")
    when "lawson_bank", "lawsonbank"
      generate_password(generator: Www::LawsonbankJp.new, site: "Lawson Bank")
    when "resona_bank", "resona", "resona_mygate"
      generate_password(generator: Www::ResonabankCoJp.new, site: "Resona Bank")
    when "mizuho_bank", "mizuho", "mizuho_direct"
      generate_password(generator: Www::MizuhobankCoJp.new, site: "Mizuho Bank")
    when "aeon_bank", "aeonbank"
      generate_password(generator: Www::AeonbankCoJp.new, site: "AEON Bank")
    when "star_flyer", "starflyer", "star_link"
      generate_password(generator: Www::StarflyerJp.new, site: "STAR LINK")
    when "yahoo_japan", "yahoo", "yahoo_japan_id"
      generate_password(generator: Www::YahooCoJp.new, site: "Yahoo! JAPAN")
    when "seven_bank", "sevenbank", "7bank"
      generate_password(generator: Www::SevenbankCoJp.new, site: "Seven Bank")
    else
      {
        error: "Unknown site: #{site}",
        available_sites: [ "sbi_securities", "nenkinnet", "kuroneko_members", "smart_ex", "rakuten_bank", "jal", "ana", "airdo", "mufg_bank", "au_jibun_bank", "sony_bank", "daiwa_next_bank", "fda", "vpass", "yucho_bank", "peach", "lawson_bank", "resona_bank", "mizuho_bank", "aeon_bank", "star_flyer", "yahoo_japan", "seven_bank" ]
      }
    end
  end

  private

  # Generic method to generate password for a given site generator
  def generate_password(generator:, site:)
    generator.create
    evaluator = Passwords::StrengthEvaluator.new(generator.password)

    {
      site: site,
      password: generator.password,
      length: generator.password.length,
      guesses_log10: evaluator.guesses_log10,
      score: evaluator.score,
      requirements: generator.requirements
    }
  end
end
