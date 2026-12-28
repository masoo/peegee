# This controller manages password generation and evaluation for mizuhobank.co.jp
class MizuhobankCoJpController < ApplicationController
  # GET /mizuhobank.co.jp
  def index
    generator = Www::MizuhobankCoJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
