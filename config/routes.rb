require 'sidekiq/web'
Sidekiq::Web.use ActionDispatch::Cookies
Sidekiq::Web.use ActionDispatch::Session::CookieStore, key: '_crypto_price_api_session'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'

end
