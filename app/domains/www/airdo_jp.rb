module Www
  # @note My AIRDOのパスワードポリシーに準拠したパスワードを生成する
  #      - 8文字以上20文字以下
  #      - 半角英大文字・半角英小文字・半角数字・記号のうち3種類以上を含む
  # @note 4種類すべてを1文字以上含めて生成し、3種類以上の要件を確実に満たす。
  # @url https://www.airdo.jp/news/2024/news-9966.html
  class AirdoJp
    attr_reader :password

    MIN_LENGTH = 8
    MAX_LENGTH = 20
    PASSWORD_LENGTH = 20
    # 公式に公表されている入力可能な記号: - _ . + $ # ! / @
    AIRDO_SYMBOLS = "-_.+$!/@#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      AIRDO_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate an airdo.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: AIRDO_SYMBOLS)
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
          uppercase: {
            required: false,
            characters: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS.join,
            description: "半角英大文字"
          },
          lowercase: {
            required: false,
            characters: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS.join,
            description: "半角英小文字"
          },
          numbers: {
            required: false,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          },
          symbols: {
            required: false,
            characters: AIRDO_SYMBOLS.join,
            description: "公式に公表されている入力可能な記号"
          }
        },
        rules: [
          "8文字以上20文字以下",
          "半角英大文字・半角英小文字・半角数字・記号のうち3種類以上を含む",
          "本ジェネレーターは4種類すべてを含む20文字を生成する",
          "使用できる記号: #{AIRDO_SYMBOLS.join}"
        ],
        url: "https://www.airdo.jp/news/2024/news-9966.html"
      }
    end
  end
end
