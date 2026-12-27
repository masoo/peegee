module Www
  # @note Vpass（三井住友カード）のパスワードポリシーに準拠したパスワードを生成する
  #      - 6桁以上20桁以下
  #      - 半角英数字混合（英字のみ、数字のみの設定は不可）
  #      - ID と同じものは設定不可
  # @note 英大文字・英小文字・数字をそれぞれ1文字以上含めて生成し、英数字混合を確実に満たす。
  # @url https://faq-mem.smbc-card.com/--69969b9ed62a40eaeef92653
  class SmbcCardCom
    attr_reader :password

    MIN_LENGTH = 6
    MAX_LENGTH = 20
    PASSWORD_LENGTH = 20
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a smbc-card.com compliant password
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
          }
        },
        rules: [
          "6桁以上20桁以下",
          "半角英数字混合（英字のみ、数字のみの設定は不可）",
          "記号は使用不可",
          "ID と同じものは設定不可",
          "本ジェネレーターは英大文字・英小文字・数字をすべて含む20文字を生成する"
        ],
        url: "https://faq-mem.smbc-card.com/--69969b9ed62a40eaeef92653"
      }
    end
  end
end
