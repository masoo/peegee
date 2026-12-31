Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", :as => :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "top#index"
  resources :ja, only: [ :index ]
  resources :txt, only: [ :index ]
  resources :g, only: [ :index ]
  resources :japanese_secret_questions, only: [ :index ]
  get "kuronekoyamato.co.jp", to: "kuronekoyamato_co_jp#index", as: "kuronekoyamato_co_jp"
  get "nenkin.go.jp", to: "nenkin_go_jp#index", as: "nenkin_go_jp"
  get "rakuten-bank.co.jp", to: "rakuten_bank_co_jp#index", as: "rakuten_bank_co_jp"
  get "sbisec.co.jp", to: "sbisec_co_jp#index", as: "sbisec_co_jp"
  get "smart-ex.jp", to: "smart_ex_jp#index", as: "smart_ex_jp"
  get "jal.co.jp", to: "jal_co_jp#index", as: "jal_co_jp"
  get "ana.co.jp", to: "ana_co_jp#index", as: "ana_co_jp"
  get "airdo.jp", to: "airdo_jp#index", as: "airdo_jp"
  get "bk.mufg.jp", to: "bk_mufg_jp#index", as: "bk_mufg_jp"
  get "jibunbank.co.jp", to: "jibunbank_co_jp#index", as: "jibunbank_co_jp"
  get "sonybank.jp", to: "sonybank_jp#index", as: "sonybank_jp"
  get "bank-daiwa.co.jp", to: "bank_daiwa_co_jp#index", as: "bank_daiwa_co_jp"
  get "fujidream.co.jp", to: "fujidream_co_jp#index", as: "fujidream_co_jp"
  get "smbc-card.com", to: "smbc_card_com#index", as: "smbc_card_com"
  get "jp-bank.japanpost.jp", to: "jp_bank_japanpost_jp#index", as: "jp_bank_japanpost_jp"
  get "flypeach.com", to: "flypeach_com#index", as: "flypeach_com"
  get "lawsonbank.jp", to: "lawsonbank_jp#index", as: "lawsonbank_jp"
  get "resonabank.co.jp", to: "resonabank_co_jp#index", as: "resonabank_co_jp"
  get "mizuhobank.co.jp", to: "mizuhobank_co_jp#index", as: "mizuhobank_co_jp"
  get "aeonbank.co.jp", to: "aeonbank_co_jp#index", as: "aeonbank_co_jp"
  get "starflyer.jp", to: "starflyer_jp#index", as: "starflyer_jp"
  get "yahoo.co.jp", to: "yahoo_co_jp#index", as: "yahoo_co_jp"
  get "sevenbank.co.jp", to: "sevenbank_co_jp#index", as: "sevenbank_co_jp"
  match "mcp", to: "mcp#handle", via: [ :get, :post, :delete ]
end
