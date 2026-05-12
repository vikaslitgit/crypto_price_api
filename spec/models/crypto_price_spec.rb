require "rails_helper"

RSpec.describe CryptoPrice, type: :model do
  # ─── Validations ───────────────────────────────────────────────────────────

  describe "validations" do
    it "is valid with all required attributes" do
      expect(build(:crypto_price)).to be_valid
    end

    it "requires coin_id" do
      price = build(:crypto_price, coin_id: nil)
      expect(price).not_to be_valid
      expect(price.errors[:coin_id]).to include("can't be blank")
    end

    it "requires price_usd" do
      price = build(:crypto_price, price_usd: nil)
      expect(price).not_to be_valid
      expect(price.errors[:price_usd]).to include("can't be blank")
    end

    it "requires price_usd to be greater than 0" do
      price = build(:crypto_price, price_usd: 0)
      expect(price).not_to be_valid
      expect(price.errors[:price_usd]).to include("must be greater than 0")
    end

    it "rejects negative price_usd" do
      price = build(:crypto_price, price_usd: -1)
      expect(price).not_to be_valid
    end

    it "requires fetched_at" do
      price = build(:crypto_price, fetched_at: nil)
      expect(price).not_to be_valid
      expect(price.errors[:fetched_at]).to include("can't be blank")
    end
  end

  # ─── Scopes ────────────────────────────────────────────────────────────────

  describe ".latest_for" do
    it "returns the most recent record for the given coin_id" do
      create(:crypto_price, coin_id: "bitcoin", fetched_at: 5.minutes.ago, price_usd: 48_000)
      newest = create(:crypto_price, coin_id: "bitcoin", fetched_at: 1.minute.ago, price_usd: 50_000)

      expect(CryptoPrice.latest_for("bitcoin")).to eq(newest)
    end

    it "returns nil when no record exists for the coin" do
      expect(CryptoPrice.latest_for("dogecoin")).to be_nil
    end

    it "does not return records belonging to a different coin" do
      create(:crypto_price, coin_id: "ethereum", price_usd: 3_000)
      expect(CryptoPrice.latest_for("bitcoin")).to be_nil
    end
  end

  describe ".recent" do
    it "orders records by fetched_at descending" do
      old   = create(:crypto_price, fetched_at: 10.minutes.ago)
      newer = create(:crypto_price, fetched_at: 2.minutes.ago)

      expect(CryptoPrice.recent.first).to eq(newer)
      expect(CryptoPrice.recent.last).to eq(old)
    end
  end
end
