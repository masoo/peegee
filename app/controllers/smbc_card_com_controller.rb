# This controller manages password generation and evaluation for smbc-card.com
class SmbcCardComController < ApplicationController
  # GET /smbc-card.com
  def index
    generator = Www::SmbcCardCom.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
