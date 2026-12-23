# This controller manages password generation and evaluation for sonybank.jp
class SonybankJpController < ApplicationController
  # GET /sonybank.jp
  def index
    generator = Www::SonybankJp.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
