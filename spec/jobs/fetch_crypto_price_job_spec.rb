require "rails_helper"

RSpec.describe FetchCryptoPriceJob, type: :job do
  let(:coin_id) { "bitcoin" }
  let(:price)   { 50_000.0 }

  # ─── Job logic — successful API call ───────────────────────────────────────

  describe "#perform — successful fetch" do
    before do
      allow(CoinGeckoService).to receive(:fetch_price).with(coin_id).and_return(price)
    end

    it "creates exactly one new CryptoPrice record" do
      expect { described_class.new.perform(coin_id) }
        .to change(CryptoPrice, :count).by(1)
    end

    it "stores the correct coin_id" do
      described_class.new.perform(coin_id)
      expect(CryptoPrice.last.coin_id).to eq(coin_id)
    end

    it "stores the correct price" do
      described_class.new.perform(coin_id)
      expect(CryptoPrice.last.price_usd).to eq(price)
    end

    it "stores fetched_at close to the current time" do
      described_class.new.perform(coin_id)
      expect(CryptoPrice.last.fetched_at).to be_within(2.seconds).of(Time.current)
    end

    it "logs a success message" do
      expect(Rails.logger).to receive(:info)
        .with(/FetchCryptoPriceJob.*bitcoin.*50000/)
      described_class.new.perform(coin_id)
    end
  end

  # ─── Fallback logic — CoinGecko API failure ────────────────────────────────

  describe "#perform — CoinGecko API failure (fallback)" do
    before do
      allow(CoinGeckoService).to receive(:fetch_price)
        .with(coin_id)
        .and_raise(CoinGeckoService::Error, "HTTP 503: Service Unavailable")
    end

    it "does NOT raise an error (job completes cleanly)" do
      expect { described_class.new.perform(coin_id) }.not_to raise_error
    end

    it "does NOT write a new CryptoPrice record" do
      expect { described_class.new.perform(coin_id) }
        .not_to change(CryptoPrice, :count)
    end

    it "preserves the last known price in the database" do
      existing = create(:crypto_price, coin_id: coin_id, price_usd: 48_000)
      described_class.new.perform(coin_id)
      expect(CryptoPrice.latest_for(coin_id)).to eq(existing)
    end

    it "logs an error message containing the API error details" do
      expect(Rails.logger).to receive(:error)
        .with(/FetchCryptoPriceJob.*Service Unavailable/)
      described_class.new.perform(coin_id)
    end
  end

  # ─── Fallback logic — unexpected / network error ───────────────────────────

  describe "#perform — unexpected StandardError (fallback)" do
    before do
      allow(CoinGeckoService).to receive(:fetch_price)
        .and_raise(StandardError, "Connection reset by peer")
    end

    it "does NOT raise an error" do
      expect { described_class.new.perform(coin_id) }.not_to raise_error
    end

    it "does NOT write a new CryptoPrice record" do
      expect { described_class.new.perform(coin_id) }
        .not_to change(CryptoPrice, :count)
    end

    it "preserves the last known price in the database" do
      existing = create(:crypto_price, coin_id: coin_id, price_usd: 45_000)
      described_class.new.perform(coin_id)
      expect(CryptoPrice.latest_for(coin_id)).to eq(existing)
    end

    it "logs an error message for unexpected errors" do
      expect(Rails.logger).to receive(:error)
        .with(/FetchCryptoPriceJob.*Connection reset/)
      described_class.new.perform(coin_id)
    end
  end

  # ─── Caching behaviour — multiple runs accumulate records ──────────────────

  describe "#perform — caching behaviour" do
    it "accumulates a new record on every successful run" do
      allow(CoinGeckoService).to receive(:fetch_price).and_return(50_000.0, 51_000.0)

      described_class.new.perform(coin_id)
      described_class.new.perform(coin_id)

      expect(CryptoPrice.where(coin_id: coin_id).count).to eq(2)
    end

    it "always returns the most recently stored price via .latest_for" do
      allow(CoinGeckoService).to receive(:fetch_price).and_return(50_000.0)
      described_class.new.perform(coin_id)

      travel 70.seconds do
        allow(CoinGeckoService).to receive(:fetch_price).and_return(51_500.0)
        described_class.new.perform(coin_id)

        expect(CryptoPrice.latest_for(coin_id).price_usd).to eq(51_500.0)
      end
    end

    it "is enqueued on the :crypto_prices queue" do
      expect(described_class.new.queue_name).to eq("crypto_prices")
    end
  end
end
