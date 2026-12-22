module Www
  # @note ANA（ANAマイレージクラブ）の Web パスワード（サイトのログイン用）のポリシーに準拠したパスワードを生成する
  #      - 8文字以上16文字以下
  #      - 半角英字と半角数字のみ（記号は使用不可）
  #      - 英字と数字の混在が必須（大文字と小文字の組み合わせは任意）
  #      - 大文字・小文字は区別される
  # @note 英大文字・英小文字・数字をそれぞれ1文字以上含めて生成し、英字と数字の混在を確実に満たす。
  # @url https://www.ana.co.jp/
  class AnaCoJp
    attr_reader :password

    PASSWORD_LENGTH = 16
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS

    # initialize
    def initialize
      @password = nil
    end

    # Generate an ana.co.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(4) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: PASSWORD_LENGTH - 3, seeds: SEEDS)
      base_characters = generators.flat_map { |generator| generator.password.chars }
      @password = base_characters.shuffle(random: SecureRandom).join
    end

    # LLM requirements
    # @return [Hash] requirements
    def requirements
      {
        length: {
          min: 8,
          max: 16,
          default: PASSWORD_LENGTH,
          current: @password&.length
        },
        character_sets: {
          letters: {
            required: true,
            min_count: 1,
            characters: (Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS + Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS).join,
            description: "半角英字（大文字・小文字の組み合わせは任意）"
          },
          numbers: {
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          }
        },
        rules: [
          "8文字以上16文字以下",
          "半角英字と半角数字のみ（記号は使用不可）",
          "英字と数字の混在が必須（大文字と小文字の組み合わせは任意）",
          "大文字・小文字は区別される",
          "本ジェネレーターは英大文字・英小文字・数字をすべて含む16文字を生成する"
        ],
        url: "https://www.ana.co.jp/"
      }
    end
  end
end
