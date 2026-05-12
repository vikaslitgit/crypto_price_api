class PricesController < ApplicationController
  def show
    coin_id = params[:symbol].downcase

    # Step 1: Try cache
    record = Rails.cache.read(cache_key(coin_id))
    source = "cache"
    # Step 2: Fallback to DB
    if record.nil?
      record = CryptoPrice.latest_for(coin_id)
      source = "db"

      # Step 3: Write to cache if found
      Rails.cache.write(cache_key(coin_id), record, expires_in: 2.minutes) if record
    end

    # Step 4: Response
    if record
      render json: {
        symbol: coin_id,
        price_usd: record.price_usd.to_f,
        fetched_at: record.fetched_at.iso8601,
        source: source
      }, status: :ok
    else
      render json: {
        error: "No price data found for '#{coin_id}'. The background job may not have run yet."
      }, status: :not_found
    end
  end

  private

  def cache_key(coin_id)
    "crypto_price_#{coin_id}"
  end
end