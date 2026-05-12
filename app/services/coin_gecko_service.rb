class CoinGeckoService
  API_KEY = ENV.fetch("COINGECKO_API_KEY")
  BASE_URL = ENV.fetch("COINGECKO_BASE_URL", "https://api.coingecko.com/api/v3")

  raise "Missing COINGECKO_API_KEY. Please set it in environment variables." if API_KEY.blank?


  # Convenience class-level entry point
  def self.fetch_price(coin_id)
    new(coin_id).fetch_price
  end

  def initialize(coin_id)
    @coin_id = coin_id
  end

  # Fetches the current USD price for @coin_id from CoinGecko.
  # Returns the price as a Float on success.
  # Raises CoinGeckoService::Error on any API-level failure.
  def fetch_price
    response = HTTParty.get(
      "#{BASE_URL}/simple/price",
      query:   { ids: @coin_id, vs_currencies: "usd" },
      headers: { "x-cg-demo-api-key" => API_KEY },
      timeout: 10
    )

    unless response.success?
      raise Error, "HTTP #{response.code}: #{response.message}"
    end

    price_data = response.parsed_response[@coin_id]
    raise Error, "No price data returned for '#{@coin_id}'" if price_data.nil?

    price_data["usd"]
  end

  # Raised when the CoinGecko API cannot be reached or returns unexpected data.
  class Error < StandardError; end
end
