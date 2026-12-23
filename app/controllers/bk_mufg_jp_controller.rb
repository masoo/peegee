# This controller manages password generation and evaluation for bk.mufg.jp
class BkMufgJpController < ApplicationController
  # GET /bk.mufg.jp
  def index
    generator = Www::BkMufgJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
