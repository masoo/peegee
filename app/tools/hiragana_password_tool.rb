# Hiragana Password Tool
class HiraganaPasswordTool < ApplicationTool
  description "Generate a password using only hiragana characters (for Japanese sites)"

  input_schema(
    properties: {
      length: { type: "integer", minimum: MIN_LENGTH, maximum: MAX_LENGTH, description: "Password length (#{MIN_LENGTH}-#{MAX_LENGTH}, default: 32)" }
    }
  )

  def call(length: 32)
    generator = Passwords::HiraganaGenerator.new
    password = generator.create(size: length)
    evaluator = Passwords::StrengthEvaluator.new(password)

    {
      password: password,
      length: password.length,
      guesses_log10: evaluator.guesses_log10,
      score: evaluator.score,
      type: "hiragana",
      description: "Password generated using only hiragana characters (あ-ん)"
    }
  end
end
