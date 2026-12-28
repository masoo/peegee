module Www
  # @note ローソン銀行（ローソン銀行ダイレクト）のパスワードポリシーに準拠したパスワードを生成する
  #      - 12文字以上32文字以下
  #      - 半角英字、半角数字、記号から2種類以上を含む
  #      - すべて同じ文字、生年月日から推測できる文字列、ダイレクトパスワードと同じ文字列は指定不可
  # @note 英大文字・英小文字・数字・記号をそれぞれ1文字以上含めて生成し、2種類以上の要件を確実に満たす。
  # @note 規則はログイン後のログインパスワード設定・変更画面に表示される（ログイン画面には記載がない）。
  # @url https://vd.lawsonbank.jp/im2l/page/lb/
  class LawsonbankJp
    attr_reader :password

    MIN_LENGTH = 12
    MAX_LENGTH = 32
    PASSWORD_LENGTH = 32
    # 設定画面に記載されている利用可能な記号（? ! # $ , . ; : ( ) < > [ ] { } _ ' ` | ~ / * - + = ^ & @ %）のうち、引用符・「<」「>」「&」などを除いたもの
    LAWSONBANK_SYMBOLS = "?!$,.;:()[]{}_~/*-+=^@%#".chars
    SEEDS = Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS +
      Passwords::StandardGenerator::DEFAULT_NUMBERS +
      LAWSONBANK_SYMBOLS

    # initialize
    def initialize
      @password = nil
    end

    # Generate a lawsonbank.jp compliant password
    # @return [String] password
    def create
      return @password if @password

      generators = Array.new(5) { Passwords::StandardGenerator.new }
      generators[0].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS)
      generators[1].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS)
      generators[2].create(size: 1, seeds: Passwords::StandardGenerator::DEFAULT_NUMBERS)
      generators[3].create(size: 1, seeds: LAWSONBANK_SYMBOLS)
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
            description: "半角英字"
          },
          numbers: {
            required: false,
            characters: Passwords::StandardGenerator::DEFAULT_NUMBERS.join,
            description: "半角数字"
          },
          symbols: {
            required: false,
            characters: LAWSONBANK_SYMBOLS.join,
            description: "設定画面に記載されている利用可能な記号の一部"
          }
        },
        rules: [
          "12文字以上32文字以下",
          "半角英字、半角数字、記号から2種類以上を含む",
          "すべて同じ文字は指定不可",
          "生年月日から推測できる文字列は指定不可",
          "ダイレクトパスワードと同じ文字列は指定不可",
          "本ジェネレーターは英大文字・英小文字・数字・記号をすべて含む32文字を生成する",
          "本ジェネレーターが使う記号: #{LAWSONBANK_SYMBOLS.join}"
        ],
        url: "https://vd.lawsonbank.jp/im2l/page/lb/"
      }
    end
  end
end
