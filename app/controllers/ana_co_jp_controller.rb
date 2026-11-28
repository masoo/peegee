# This controller manages password generation and evaluation for ana.co.jp
class AnaCoJpController < ApplicationController
  # GET /ana.co.jp
  def index
    generator = Www::AnaCoJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
