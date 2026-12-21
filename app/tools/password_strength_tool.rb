# frozen_string_literal: true

class PasswordStrengthTool < ApplicationTool
  description "Evaluate the strength and security of a password"

  input_schema(
    properties: {
      password: { type: "string", minLength: 1, maxLength: MAX_LENGTH, description: "The password to evaluate (up to #{MAX_LENGTH} characters)" }
    },
    required: [ "password" ]
  )

  def call(password:)
    evaluator = Passwords::StrengthEvaluator.new(password)
    password_chars = password.chars

    {
      password_length: password.length,
      guesses_log10: evaluator.guesses_log10,
      score: evaluator.score,
      options: {
        include_uppercase: password_chars.any? { |char| Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS.include?(char) },
        include_lowercase: password_chars.any? { |char| Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS.include?(char) },
        include_numbers: password_chars.any? { |char| Passwords::StandardGenerator::DEFAULT_NUMBERS.include?(char) },
        include_symbols: password_chars.any? { |char| Passwords::StandardGenerator::DEFAULT_SYMBOLS.include?(char) },
        exclude_lookalike: password_chars.any? { |char| Passwords::StandardGenerator::EXCLUDE_LOOK_ALIKE_CHARACTERS.include?(char) }
      }
    }
  end
end
