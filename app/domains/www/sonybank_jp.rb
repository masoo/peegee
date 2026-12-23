module Www
  # @note ソニー銀行のパスワードポリシーに準拠したパスワードを生成する
  #      - 8文字以上32文字以内
  #      - 半角英字・半角数字・記号が使用可能
  #      - 半角英字と半角数字をそれぞれ1文字以上含む
  #      - 英字は大文字と小文字が識別される
  # @note 英大文字・英小文字・数字・記号をそれぞれ1文字以上含めて生成する。
  # @url https://sonybank.jp/corporate/disclosure/press/2024/1106-01.html
  class SonybankJp
    attr_reader :password

    MIN_LENGTH = 8
    MAX_LENGTH = 32
    PASSWORD_LENGTH = 32
    # ログイン画面に記載されている使用可能な記号: # $ + - . / : ? @ [ ] ^ _ |
    SONYBANK_SYMBOLS = "$+-./:?@[]^_|#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      SONYBANK_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a sonybank.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: SONYBANK_SYMBOLS)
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
            description: "半角英字（大文字と小文字は識別される）"
          },
          numbers: {
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          },
          symbols: {
            required: false,
            characters: SONYBANK_SYMBOLS.join,
            description: "ログイン画面に記載されている使用可能な記号"
          }
        },
        rules: [
          "8文字以上32文字以内",
          "半角英字と半角数字をそれぞれ1文字以上含む",
          "英字は大文字と小文字が識別される",
          "本ジェネレーターは英大文字・英小文字・数字・記号をすべて含む32文字を生成する",
          "使用できる記号: #{SONYBANK_SYMBOLS.join}"
        ],
        url: "https://sonybank.jp/corporate/disclosure/press/2024/1106-01.html"
      }
    end
  end
end
