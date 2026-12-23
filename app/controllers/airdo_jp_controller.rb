# This controller manages password generation and evaluation for airdo.jp
class AirdoJpController < ApplicationController
  # GET /airdo.jp
  def index
    generator = Www::AirdoJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
