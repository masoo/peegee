# This controller manages password generation and evaluation for resonabank.co.jp
class ResonabankCoJpController < ApplicationController
  # GET /resonabank.co.jp
  def index
    generator = Www::ResonabankCoJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
