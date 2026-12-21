# frozen_string_literal: true

class PasswordGeneratorTool < ApplicationTool
  description "Generate a secure password with customizable options"

  input_schema(
    properties: {
      length: { type: "integer", minimum: MIN_LENGTH, maximum: MAX_LENGTH, description: "Password length (#{MIN_LENGTH}-#{MAX_LENGTH}, default: 32)" },
      include_uppercase: { type: "boolean", description: "Include uppercase letters (default: true)" },
      include_lowercase: { type: "boolean", description: "Include lowercase letters (default: true)" },
      include_numbers: { type: "boolean", description: "Include numbers (default: true)" },
      include_symbols: { type: "boolean", description: "Include symbols (default: true)" },
      exclude_lookalike: { type: "boolean", description: "Exclude lookalike characters like 0,o,O,1,l,I,|,g,q,9 (default: true)" }
    }
  )

  def call(
    length: 32,
    include_uppercase: true,
    include_lowercase: true,
    include_numbers: true,
    include_symbols: true,
    exclude_lookalike: true
  )
    seeds = []
    seeds += Passwords::StandardGenerator::DEFAULT_UPPERCASE_ALPHABETS if include_uppercase
    seeds += Passwords::StandardGenerator::DEFAULT_LOWERCASE_ALPHABETS if include_lowercase
    seeds += Passwords::StandardGenerator::DEFAULT_NUMBERS if include_numbers
    seeds += Passwords::StandardGenerator::DEFAULT_SYMBOLS if include_symbols

    if seeds.empty?
      return { error: "At least one character type must be included" }
    end

    excluded = exclude_lookalike ? Passwords::StandardGenerator::EXCLUDE_LOOK_ALIKE_CHARACTERS : []

    generator = Passwords::StandardGenerator.new
    password = generator.create(size: length, seeds: seeds, excluded: excluded)
    evaluator = Passwords::StrengthEvaluator.new(password)

    {
      password: password,
      length: password.length,
      guesses_log10: evaluator.guesses_log10,
      score: evaluator.score,
      options: {
        include_uppercase: include_uppercase,
        include_lowercase: include_lowercase,
        include_numbers: include_numbers,
        include_symbols: include_symbols,
        exclude_lookalike: exclude_lookalike
      }
    }
  end
end
