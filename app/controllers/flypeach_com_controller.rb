# This controller manages password generation and evaluation for flypeach.com
class FlypeachComController < ApplicationController
  # GET /flypeach.com
  def index
    generator = Www::FlypeachCom.new
    @password = generator.create
    evaluator = Passwords::StrengthEvaluator.new(@password)
    @guesses_log10 = evaluator.guesses_log10
    @score = evaluator.score

    render_password_response
  end
end
