# This controller manages password generation and evaluation for yahoo.co.jp
class YahooCoJpController < ApplicationController
  # GET /yahoo.co.jp
  def index
    generator = Www::YahooCoJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
