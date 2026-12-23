module Www
  # @note auじぶん銀行のパスワードポリシーに準拠したパスワードを生成する
  #      - 6桁以上16桁以内
  #      - 半角英字と半角数字をどちらも含む
  #      - 記号も利用可能
  # @note 英大文字・英小文字・数字・記号をそれぞれ1文字以上含めて生成する。
  # @url https://help.jibunbank.co.jp/faq_detail.html?id=518
  class JibunbankCoJp
    attr_reader :password

    MIN_LENGTH = 6
    MAX_LENGTH = 16
    PASSWORD_LENGTH = 16
    # 公式に公表されている利用可能な記号: @ _ - . ? / ~ +
    JIBUNBANK_SYMBOLS = "@_-.?/~+".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      JIBUNBANK_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a jibunbank.co.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: JIBUNBANK_SYMBOLS)
      generators[4].create(size: PASSWORD_LENGTH - 4, seeds: SEEDS)
      base_characters = generators.flat_map { |generator| generator.password.chars }
      @password = base_characters.shuffle(random: SecureRandom).join
    end

    # LLM requirements
    # @return [Hash] requirements
    def requirements
      {
        length: {
          min: MIN_LENGTH,
          max: MAX_LENGTH,
          default: PASSWORD_LENGTH,
          current: @password&.length
        },
        character_sets: {
          letters: {
            required: true,
            min_count: 1,
            characters: (Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS + Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS).join,
            description: "半角英字"
          },
          numbers: {
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          },
          symbols: {
            required: false,
            characters: JIBUNBANK_SYMBOLS.join,
            description: "公式に公表されている利用可能な記号"
          }
        },
        rules: [
          "6桁以上16桁以内",
          "半角英字と半角数字をどちらも含む",
          "本ジェネレーターは英大文字・英小文字・数字・記号をすべて含む16文字を生成する",
          "使用できる記号: #{JIBUNBANK_SYMBOLS.join}"
        ],
        url: "https://help.jibunbank.co.jp/faq_detail.html?id=518"
      }
    end
  end
end
