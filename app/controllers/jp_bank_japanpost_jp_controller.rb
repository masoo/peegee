# This controller manages password generation and evaluation for jp-bank.japanpost.jp
class JpBankJapanpostJpController < ApplicationController
  # GET /jp-bank.japanpost.jp
  def index
    generator = Www::JpBankJapanpostJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
