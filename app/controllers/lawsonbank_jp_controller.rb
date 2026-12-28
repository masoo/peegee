# This controller manages password generation and evaluation for lawsonbank.jp
class LawsonbankJpController < ApplicationController
  # GET /lawsonbank.jp
  def index
    generator = Www::LawsonbankJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
