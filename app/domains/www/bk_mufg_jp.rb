module Www
  # @note 三菱UFJ銀行（三菱UFJダイレクト）のパスワードポリシーに準拠したパスワードを生成する
  #      - 8桁以上16桁以内
  #      - 半角英数字と半角記号のうち2種類以上を組み合わせる（英字のみ・数字のみ・記号のみは不可）
  #      - アルファベットは大文字・小文字を区別する
  # @note 英大文字・英小文字・数字・記号をそれぞれ1文字以上含めて生成し、2種類以上の要件を確実に満たす。
  # @url https://directg.s.bk.mufg.jp/refresh/ib_help_sp/shokai_touroku.html
  class BkMufgJp
    attr_reader :password

    MIN_LENGTH = 8
    MAX_LENGTH = 16
    PASSWORD_LENGTH = 16
    # 公式に公表されている利用可能な記号: # $ + - . / : = ? @ [ ] ^ _ ` |
    MUFG_SYMBOLS = "$+-./:=?@[]^_`|#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      MUFG_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a bk.mufg.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: MUFG_SYMBOLS)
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
            required: false,
            characters: (Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS + Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS).join,
            description: "半角英字（大文字・小文字は区別される）"
          },
          numbers: {
            required: false,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          },
          symbols: {
            required: false,
            characters: MUFG_SYMBOLS.join,
            description: "公式に公表されている利用可能な記号"
          }
        },
        rules: [
          "8桁以上16桁以内",
          "英字・数字・記号のうち2種類以上を組み合わせる",
          "アルファベットは大文字・小文字を区別する",
          "本ジェネレーターは英大文字・英小文字・数字・記号をすべて含む16文字を生成する",
          "使用できる記号: #{MUFG_SYMBOLS.join}"
        ],
        url: "https://directg.s.bk.mufg.jp/refresh/ib_help_sp/shokai_touroku.html"
      }
    end
  end
end
