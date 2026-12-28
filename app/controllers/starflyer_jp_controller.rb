# This controller manages password generation and evaluation for starflyer.jp
class StarflyerJpController < ApplicationController
  # GET /starflyer.jp
  def index
    generator = Www::StarflyerJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
