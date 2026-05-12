FactoryBot.define do
  factory :crypto_price do
    coin_id    { "bitcoin" }
    price_usd  { 50_000.00 }
    fetched_at { Time.current }
  end
end
