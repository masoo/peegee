module Www
  # @note Yahoo! JAPAN IDのパスワードポリシーに準拠したパスワードを生成する
  #      - 15文字以上32文字以内
  #      - 半角英字（A〜Z、a〜z）・数字（0〜9）・記号が使用可能
  #      - 「<」や「&{」など、使用できない文字や組み合わせがある
  # @note 使用できない組み合わせを避けるため、公式ヘルプに記載されている記号の一部だけを使う。
  #       英大文字・英小文字・数字・記号をそれぞれ1文字以上含めて生成する。
  # @url https://support.yahoo-net.jp/PccLogin/s/article/H000004639
  class YahooCoJp
    attr_reader :password

    MIN_LENGTH = 15
    MAX_LENGTH = 32
    PASSWORD_LENGTH = 32
    # 公式ヘルプに記載されている記号のうち、引用符・バックスラッシュ・「&」・波括弧などを除いたもの
    YAHOO_SYMBOLS = "!$%()=~-^@[];:,./+*?_#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      YAHOO_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a yahoo.co.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: YAHOO_SYMBOLS)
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
            characters: YAHOO_SYMBOLS.join,
            description: "公式ヘルプに記載されている記号の一部"
          }
        },
        rules: [
          "15文字以上32文字以内",
          "半角英字・数字・記号が使用可能",
          "「<」や「&{」など、使用できない文字や組み合わせがある",
          "本ジェネレーターは英大文字・英小文字・数字・記号をすべて含む32文字を生成する",
          "本ジェネレーターが使う記号: #{YAHOO_SYMBOLS.join}"
        ],
        url: "https://support.yahoo-net.jp/PccLogin/s/article/H000004639"
      }
    end
  end
end
