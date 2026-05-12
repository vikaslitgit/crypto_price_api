class FetchCryptoPriceJob < ApplicationJob
  queue_as :crypto_prices

  def perform(coin_ids)
    coin_ids.each do |coin_id|
      fetch_and_store(coin_id)
    end
  end

  private

  def fetch_and_store(coin_id)
    price = CoinGeckoService.fetch_price(coin_id)

    crypto_record = CryptoPrice.create!(
      coin_id: coin_id,
      price_usd: price,
      fetched_at: Time.current
    )
    Rails.cache.write(
      "crypto_price_#{coin_id}",
      crypto_record,
      expires_in: 2.minutes
    )
    Rails.logger.info "[FetchCryptoPriceJob] Stored price for #{coin_id}: $#{price}"

  rescue CoinGeckoService::Error => e
    Rails.logger.error "[FetchCryptoPriceJob] API error for #{coin_id}: #{e.message}"

  rescue StandardError => e
    Rails.logger.error "[FetchCryptoPriceJob] Unexpected error for #{coin_id}: #{e.message}"
  end
end
