module Www
  # @note Peach アカウントのパスワードポリシーに準拠したパスワードを生成する
  #      - 8文字以上32文字以下
  #      - 英字と数字をどちらも1文字以上含む
  # @note 英大文字・英小文字・数字・記号をそれぞれ1文字以上含めて生成する。
  # @url https://booking.flypeach.com/jp/members/register
  class FlypeachCom
    attr_reader :password

    MIN_LENGTH = 8
    MAX_LENGTH = 32
    PASSWORD_LENGTH = 32
    # 登録画面の検証は半角記号をすべて受け付けるが、引用符やバックスラッシュなどを除いた記号に絞っている
    PEACH_SYMBOLS = "!$%*+-./:;=?@^_~#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      PEACH_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a flypeach.com compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: PEACH_SYMBOLS)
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
            characters: PEACH_SYMBOLS.join,
            description: "半角記号の一部"
          }
        },
        rules: [
          "8文字以上32文字以下",
          "英字と数字をどちらも1文字以上含む",
          "本ジェネレーターは英大文字・英小文字・数字・記号をすべて含む32文字を生成する",
          "本ジェネレーターが使う記号: #{PEACH_SYMBOLS.join}"
        ],
        url: "https://booking.flypeach.com/jp/members/register"
      }
    end
  end
end
