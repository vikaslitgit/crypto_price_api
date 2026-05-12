require 'sidekiq/web'
Sidekiq::Web.use ActionDispatch::Cookies
Sidekiq::Web.use ActionDispatch::Session::CookieStore, key: '_crypto_price_api_session'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'

  # Dashboard — serves public/index.html at the root
  root to: proc { [200, { 'Content-Type' => 'text/html' }, [File.read(Rails.root.join('public/index.html'))]] }

  # GET /prices/:symbol — returns the latest cached price for a given crypto symbol
  get "/prices/:symbol", to: "prices#show"
end
