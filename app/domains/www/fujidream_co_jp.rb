module Www
  # @note FDAメンバーズ（フジドリームエアラインズ）のパスワードポリシーに準拠したパスワードを生成する
  #      - 8文字以上16文字以内
  #      - 半角アルファベット大文字・小文字・数字を組み合わせる
  # @url https://members.fujidream.co.jp/memberinfomation/register
  class FujidreamCoJp
    attr_reader :password

    MIN_LENGTH = 8
    MAX_LENGTH = 16
    PASSWORD_LENGTH = 16
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a fujidream.co.jp compliant password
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
          }
        },
        rules: [
          "8文字以上16文字以内",
          "半角アルファベット大文字・小文字・数字を組み合わせる",
          "記号は使用不可"
        ],
        url: "https://members.fujidream.co.jp/memberinfomation/register"
      }
    end
  end
end
