require "rails_helper"

RSpec.describe "Prices API", type: :request do
  # ─── GET /prices/:symbol — cache hit ──────────────────────────────────────

  describe "GET /prices/:symbol" do
    context "when a cached price exists (cache hit)" do
      let!(:record) do
        create(:crypto_price,
               coin_id:    "bitcoin",
               price_usd:  50_000.00,
               fetched_at: 30.seconds.ago)
      end

      it "returns HTTP 200" do
        get "/prices/bitcoin"
        expect(response).to have_http_status(:ok)
      end

      it "returns JSON with symbol, price_usd and fetched_at" do
        get "/prices/bitcoin"
        json = response.parsed_body

        expect(json["symbol"]).to    eq("bitcoin")
        expect(json["price_usd"]).to eq(50_000.00)
        expect(json["fetched_at"]).to be_present
      end

      it "returns the most recent price when multiple records exist" do
        create(:crypto_price, coin_id: "bitcoin", price_usd: 47_000.00, fetched_at: 5.minutes.ago)

        get "/prices/bitcoin"
        expect(response.parsed_body["price_usd"]).to eq(50_000.00)
      end

      it "is case-insensitive — normalises symbol to lowercase" do
        get "/prices/BITCOIN"
        json = response.parsed_body

        expect(response).to have_http_status(:ok)
        expect(json["symbol"]).to    eq("bitcoin")
        expect(json["price_usd"]).to eq(50_000.00)
      end

      it "returns fetched_at as an ISO 8601 timestamp" do
        get "/prices/bitcoin"
        fetched_at = response.parsed_body["fetched_at"]
        expect { Time.iso8601(fetched_at) }.not_to raise_error
      end
    end

    # ─── Fallback — external API is down but DB still has last known price ───

    context "fallback: external API is down but last known price is in DB" do
      let!(:last_known) do
        create(:crypto_price,
               coin_id:    "ethereum",
               price_usd:  3_200.00,
               fetched_at: 90.seconds.ago)
      end

      it "continues to serve the last known price (HTTP 200)" do
        # No new job run simulated — DB has only the old record
        get "/prices/ethereum"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["price_usd"]).to eq(3_200.00)
      end
    end

    # ─── Cache miss — no price ever stored for this coin ────────────────────

    context "when no cached price exists (cache miss)" do
      it "returns HTTP 404" do
        get "/prices/dogecoin"
        expect(response).to have_http_status(:not_found)
      end

      it "returns an informative error message" do
        get "/prices/dogecoin"
        json = response.parsed_body

        expect(json["error"]).to include("dogecoin")
      end
    end

    # ─── Caching behaviour — each successful job run stores a new record ─────

    context "caching behaviour: prices accumulate over time" do
      it "each persisted price is independently retrievable" do
        create(:crypto_price, coin_id: "bitcoin", price_usd: 49_000, fetched_at: 3.minutes.ago)
        create(:crypto_price, coin_id: "bitcoin", price_usd: 50_000, fetched_at: 1.minute.ago)

        get "/prices/bitcoin"

        expect(response.parsed_body["price_usd"]).to eq(50_000.0)
        expect(CryptoPrice.where(coin_id: "bitcoin").count).to eq(2)
      end
    end
  end
end
