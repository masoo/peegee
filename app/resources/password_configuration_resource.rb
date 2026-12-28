# frozen_string_literal: true

class PasswordConfigurationResource < ApplicationResource
  uri "password/configuration"
  resource_name "Password Configuration"
  description "Available password generation options and site-specific requirements"
  mime_type "application/json"

  def self.content
    JSON.generate({
      general_options: {
        default_length: 32,
        available_lengths: (ApplicationTool::MIN_LENGTH..ApplicationTool::MAX_LENGTH).to_a,
        character_types: {
          uppercase: "A-Z",
          lowercase: "a-z",
          numbers: "0-9",
          symbols: '!"#$%&\'()*+,-./:;<=>?@[\]^_`{|}~'
        },
        lookalike_characters: "0oO1lI|gq9",
        guesses_log10_levels: {
          very_weak: "< 3",
          weak: "3-6",
          fair: "6-8",
          strong: "8-10",
          very_strong: "> 10"
        },
        score_levels: {
          0 => "Very Weak",
          1 => "Weak",
          2 => "Fair",
          3 => "Strong",
          4 => "Very Strong"
        }
      },
      japanese_options: {
        hiragana: {
          characters: "あ-ん",
          total_count: 46,
          description: "Suitable for Japanese sites requiring hiragana passwords"
        }
      },
      site_specific_requirements: {
        sbi_securities: {
          name: "SBI証券",
          length: 20,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          special_requirement: "Must include at least 2 special characters",
          site_url: "https://www.sbisec.co.jp"
        },
        nenkinnet: {
          name: "ねんきんネット",
          length: 20,
          required_types: [ "uppercase", "lowercase", "numbers" ],
          forbidden_types: [ "symbols" ],
          site_url: "https://www.nenkin.go.jp"
        },
        kuroneko_members: {
          name: "クロネコメンバーズ",
          length: Www::KuronekoyamatoCoJp::PASSWORD_LENGTH,
          min_length: 8,
          max_length: 15,
          required_types: [ "letters", "numbers", "symbols" ],
          allowed_symbols: Www::KuronekoyamatoCoJp::KURONEKO_SYMBOLS.join,
          special_requirement: "At least 2 of {letters, numbers, symbols}; generated passwords include all 3.",
          site_url: "https://www.kuronekoyamato.co.jp"
        },
        smart_ex: {
          name: "スマートEX",
          length: 8,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          site_url: "https://www.smart-ex.jp"
        },
        rakuten_bank: {
          name: "楽天銀行",
          length: 12,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          allowed_symbols: "$-./:@[]_#&?",
          special_requirement: "Must use only specific symbols: $-./:@[]_#&?",
          site_url: "https://www.rakuten-bank.co.jp/guide/etc/password.html"
        },
        jal: {
          name: "JALマイレージバンク",
          length: 32,
          min_length: 8,
          max_length: nil,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          allowed_symbols: '!"#$%&()+,-./:;<=>@[]^_{',
          special_requirement: "At least 2 of {uppercase, lowercase, numbers, symbols}; no documented max length. Allowed symbols are the officially published set.",
          site_url: "https://www.jal.co.jp/jp/ja/jmb/jmb-login/password/"
        },
        ana: {
          name: "ANAマイレージクラブ",
          length: 16,
          min_length: 8,
          max_length: 16,
          required_types: [ "letters", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Web password (site login). Must mix letters and numbers; upper/lower case combination is optional but case-sensitive.",
          site_url: "https://www.ana.co.jp/"
        },
        airdo: {
          name: "My AIRDO",
          length: Www::AirdoJp::PASSWORD_LENGTH,
          min_length: Www::AirdoJp::MIN_LENGTH,
          max_length: Www::AirdoJp::MAX_LENGTH,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          allowed_symbols: Www::AirdoJp::AIRDO_SYMBOLS.join,
          special_requirement: "At least 3 of {uppercase, lowercase, numbers, symbols}; generated passwords include all 4.",
          site_url: "https://www.airdo.jp/news/2024/news-9966.html"
        },
        mufg_bank: {
          name: "三菱UFJ銀行（三菱UFJダイレクト）",
          length: Www::BkMufgJp::PASSWORD_LENGTH,
          min_length: Www::BkMufgJp::MIN_LENGTH,
          max_length: Www::BkMufgJp::MAX_LENGTH,
          required_types: [ "letters", "numbers", "symbols" ],
          allowed_symbols: Www::BkMufgJp::MUFG_SYMBOLS.join,
          special_requirement: "IB login password. At least 2 of {letters, numbers, symbols}; generated passwords include all 3.",
          site_url: "https://directg.s.bk.mufg.jp/refresh/ib_help_sp/shokai_touroku.html"
        },
        au_jibun_bank: {
          name: "auじぶん銀行",
          length: Www::JibunbankCoJp::PASSWORD_LENGTH,
          min_length: Www::JibunbankCoJp::MIN_LENGTH,
          max_length: Www::JibunbankCoJp::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          allowed_symbols: Www::JibunbankCoJp::JIBUNBANK_SYMBOLS.join,
          special_requirement: "Must include both letters and numbers; symbols are optional and limited to the published set.",
          site_url: "https://help.jibunbank.co.jp/faq_detail.html?id=518"
        },
        sony_bank: {
          name: "ソニー銀行",
          length: Www::SonybankJp::PASSWORD_LENGTH,
          min_length: Www::SonybankJp::MIN_LENGTH,
          max_length: Www::SonybankJp::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          allowed_symbols: Www::SonybankJp::SONYBANK_SYMBOLS.join,
          special_requirement: "Must include at least one letter and one number; symbols are optional and limited to the published set.",
          site_url: "https://sonybank.jp/corporate/disclosure/press/2024/1106-01.html"
        },
        daiwa_next_bank: {
          name: "大和ネクスト銀行",
          length: Www::BankDaiwaCoJp::PASSWORD_LENGTH,
          min_length: Www::BankDaiwaCoJp::MIN_LENGTH,
          max_length: Www::BankDaiwaCoJp::MAX_LENGTH,
          required_types: [ "uppercase", "lowercase", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Must include a number, an uppercase letter and a lowercase letter.",
          site_url: "https://www.bank-daiwa.co.jp/faq/detail/1018.html"
        },
        fda: {
          name: "FDAメンバーズ（フジドリームエアラインズ）",
          length: Www::FujidreamCoJp::PASSWORD_LENGTH,
          min_length: Www::FujidreamCoJp::MIN_LENGTH,
          max_length: Www::FujidreamCoJp::MAX_LENGTH,
          required_types: [ "uppercase", "lowercase", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Must combine uppercase letters, lowercase letters and numbers.",
          site_url: "https://members.fujidream.co.jp/memberinfomation/register"
        },
        vpass: {
          name: "Vpass（三井住友カード）",
          length: Www::SmbcCardCom::PASSWORD_LENGTH,
          min_length: Www::SmbcCardCom::MIN_LENGTH,
          max_length: Www::SmbcCardCom::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Must mix letters and numbers. Must differ from the Vpass ID.",
          site_url: "https://faq-mem.smbc-card.com/--69969b9ed62a40eaeef92653"
        },
        yucho_bank: {
          name: "ゆうちょ銀行（ゆうちょダイレクト）",
          length: Www::JpBankJapanpostJp::PASSWORD_LENGTH,
          min_length: Www::JpBankJapanpostJp::MIN_LENGTH,
          max_length: Www::JpBankJapanpostJp::MAX_LENGTH,
          required_types: [ "uppercase", "lowercase", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Login password for Yucho Direct. Must include an uppercase letter, a lowercase letter and a number.",
          site_url: "https://www.jp-bank.japanpost.jp/aboutus/press/2021/pdf/pr210409_02.pdf"
        },
        peach: {
          name: "Peach アカウント",
          length: Www::FlypeachCom::PASSWORD_LENGTH,
          min_length: Www::FlypeachCom::MIN_LENGTH,
          max_length: Www::FlypeachCom::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          allowed_symbols: Www::FlypeachCom::PEACH_SYMBOLS.join,
          special_requirement: "Must include both letters and numbers; symbols are optional.",
          site_url: "https://booking.flypeach.com/jp/members/register"
        },
        lawson_bank: {
          name: "ローソン銀行（ローソン銀行ダイレクト）",
          length: Www::LawsonbankJp::PASSWORD_LENGTH,
          min_length: Www::LawsonbankJp::MIN_LENGTH,
          max_length: Www::LawsonbankJp::MAX_LENGTH,
          required_types: [ "letters", "numbers", "symbols" ],
          allowed_symbols: Www::LawsonbankJp::LAWSONBANK_SYMBOLS.join,
          special_requirement: "Login password for Lawson Bank Direct. At least 2 of {letters, numbers, symbols}; generated passwords include all 3 and use a subset of the published symbols.",
          site_url: "https://vd.lawsonbank.jp/im2l/page/lb/"
        },
        resona_bank: {
          name: "りそな銀行（マイゲート）",
          length: Www::ResonabankCoJp::PASSWORD_LENGTH,
          min_length: Www::ResonabankCoJp::MIN_LENGTH,
          max_length: Www::ResonabankCoJp::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Login password for My Gate. Must mix letters and numbers; case-sensitive.",
          site_url: "https://www.resonabank.co.jp/kojin/app/faq/faq_smartapp_0021.html"
        },
        mizuho_bank: {
          name: "みずほ銀行（みずほダイレクト）",
          length: Www::MizuhobankCoJp::PASSWORD_LENGTH,
          min_length: Www::MizuhobankCoJp::MIN_LENGTH,
          max_length: Www::MizuhobankCoJp::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Login password for Mizuho Direct. Must mix letters and numbers; case-sensitive.",
          site_url: "https://www.faq.mizuhobank.co.jp/faq/show/250?site_domain=default"
        },
        aeon_bank: {
          name: "イオン銀行",
          length: Www::AeonbankCoJp::PASSWORD_LENGTH,
          min_length: Www::AeonbankCoJp::MIN_LENGTH,
          max_length: Www::AeonbankCoJp::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          forbidden_types: [ "symbols" ],
          special_requirement: "Login password for AEON Bank Direct. Must mix letters and numbers; case-sensitive.",
          site_url: "https://www.aeonbank.co.jp/guide/taiken/01_initial_registration/KBC11BN003B.html"
        },
        star_flyer: {
          name: "スターフライヤー（STAR LINK）",
          length: Www::StarflyerJp::PASSWORD_LENGTH,
          min_length: Www::StarflyerJp::MIN_LENGTH,
          max_length: Www::StarflyerJp::MAX_LENGTH,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          allowed_symbols: Www::StarflyerJp::STARFLYER_SYMBOLS.join,
          special_requirement: "Must include uppercase, lowercase, a number and a symbol. The max length and symbol set come from the validation pattern loaded by the member site, not from published guidance.",
          site_url: "https://www.starflyer.jp/mp/member/register"
        },
        yahoo_japan: {
          name: "Yahoo! JAPAN ID",
          length: Www::YahooCoJp::PASSWORD_LENGTH,
          min_length: Www::YahooCoJp::MIN_LENGTH,
          max_length: Www::YahooCoJp::MAX_LENGTH,
          required_types: [ "uppercase", "lowercase", "numbers", "symbols" ],
          allowed_symbols: Www::YahooCoJp::YAHOO_SYMBOLS.join,
          special_requirement: "No character type is mandatory. Some characters and combinations such as '<' and '&{' are rejected, so generated passwords use a subset of the published symbols.",
          site_url: "https://support.yahoo-net.jp/PccLogin/s/article/H000004639"
        },
        seven_bank: {
          name: "セブン銀行（ダイレクトバンキング）",
          length: Www::SevenbankCoJp::PASSWORD_LENGTH,
          min_length: Www::SevenbankCoJp::MIN_LENGTH,
          max_length: Www::SevenbankCoJp::MAX_LENGTH,
          required_types: [ "letters", "numbers" ],
          special_requirement: "Logon password for Direct Banking. Must include both letters and numbers; case-sensitive. Generated passwords use letters and numbers only.",
          site_url: "https://faqsearch.sevenbank.co.jp/answer/68c01c3c0aed5a17102b6177/"
        }
      },
      recommendations: {
        minimum_length: 12,
        recommended_length: 16,
        best_practice_length: 20,
        use_all_character_types: true,
        avoid_personal_information: true,
        unique_per_site: true,
        regular_rotation: "3-6 months for sensitive accounts"
      }
    })
  end
end
