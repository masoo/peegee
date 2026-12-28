# This controller manages password generation and evaluation for aeonbank.co.jp
class AeonbankCoJpController < ApplicationController
  # GET /aeonbank.co.jp
  def index
    generator = Www::AeonbankCoJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
