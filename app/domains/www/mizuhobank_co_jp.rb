module Www
  # @note みずほ銀行（みずほダイレクト）のパスワードポリシーに準拠したパスワードを生成する
  #      - 6桁以上32桁以下
  #      - 半角英数字混在（アルファベットと数字を組み合わせ、アルファベットを必ず1文字以上含む）
  #      - 大文字・小文字は区別される
  # @note 英大文字・英小文字・数字をそれぞれ1文字以上含めて生成し、英数字混在を確実に満たす。
  # @url https://www.faq.mizuhobank.co.jp/faq/show/250?site_domain=default
  class MizuhobankCoJp
    attr_reader :password

    MIN_LENGTH = 6
    MAX_LENGTH = 32
    PASSWORD_LENGTH = 32
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a mizuhobank.co.jp compliant password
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
            description: "半角英字（大文字・小文字は区別される）"
          },
          numbers: {
            required: true,
            min_count: 1,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          }
        },
        rules: [
          "6桁以上32桁以下",
          "半角英数字混在（アルファベットを必ず1文字以上含む）",
          "記号は使用不可",
          "大文字・小文字は区別される",
          "本ジェネレーターは英大文字・英小文字・数字をすべて含む32文字を生成する"
        ],
        url: "https://www.faq.mizuhobank.co.jp/faq/show/250?site_domain=default"
      }
    end
  end
end
