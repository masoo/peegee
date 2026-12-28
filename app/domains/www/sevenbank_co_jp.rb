module Www
  # @note セブン銀行（ダイレクトバンキング）のパスワードポリシーに準拠したパスワードを生成する
  #      - 6文字以上32文字以内
  #      - 半角英数字を必ず含める（英字のみ・数字のみは不可）
  #      - 英字の大文字・小文字は区別される
  #      - 生年月日や電話番号など推測されやすいものは不可
  # @note ログオン画面のソフトウェアキーボードには記号があるが、使える記号は明記されていないため、記号を使わず英大文字・英小文字・数字のみで生成する。
  # @url https://faqsearch.sevenbank.co.jp/answer/68c01c3c0aed5a17102b6177/
  class SevenbankCoJp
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

    # Generate a sevenbank.co.jp compliant password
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
          "6文字以上32文字以内",
          "半角英数字を必ず含める（英字のみ・数字のみは不可）",
          "英字の大文字・小文字は区別される",
          "生年月日や電話番号など推測されやすいものは不可",
          "本ジェネレーターは記号を使わず、英大文字・英小文字・数字をすべて含む32文字を生成する"
        ],
        url: "https://faqsearch.sevenbank.co.jp/answer/68c01c3c0aed5a17102b6177/"
      }
    end
  end
end
