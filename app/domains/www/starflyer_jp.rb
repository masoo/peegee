module Www
  # @note スターフライヤー（STAR LINK）のパスワードポリシーに準拠したパスワードを生成する
  #      - 8文字以上
  #      - 小文字、大文字、数字、および記号を含む
  # @note 文字数の上限と使用できる記号は案内文に書かれていないため、マイページが読み込む検証用の正規表現（8〜16文字、記号は @ $ ! % # * ? &）に合わせている。
  # @url https://www.starflyer.jp/mp/member/register
  class StarflyerJp
    attr_reader :password

    MIN_LENGTH = 8
    MAX_LENGTH = 16
    PASSWORD_LENGTH = 16
    # マイページの検証で使われている記号: @ $ ! % # * ? &
    STARFLYER_SYMBOLS = "@$!%*?&#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      STARFLYER_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a starflyer.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: STARFLYER_SYMBOLS)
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
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS.join,
            description: "半角英大文字"
          },
          lowercase: {
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS.join,
            description: "半角英小文字"
          },
          numbers: {
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          },
          symbols: {
            required: true,
            min_count: 1,
            characters: STARFLYER_SYMBOLS.join,
            description: "マイページの検証で使われている記号"
          }
        },
        rules: [
          "8文字以上",
          "小文字、大文字、数字、および記号を含む",
          "文字数の上限と使用できる記号は案内文に書かれていない",
          "本ジェネレーターはマイページの検証に合わせて16文字を生成する",
          "本ジェネレーターが使う記号: #{STARFLYER_SYMBOLS.join}"
        ],
        url: "https://www.starflyer.jp/mp/member/register"
      }
    end
  end
end
