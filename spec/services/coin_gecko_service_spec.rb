require "rails_helper"

RSpec.describe CoinGeckoService do
  let(:coin_id)          { "bitcoin" }
  let(:api_response_ok)  { { coin_id => { "usd" => 50_000.0 } } }

  # Helper — builds a fake HTTParty response double
  def stub_http(success:, body: api_response_ok, code: 200, message: "OK")
    double("HTTParty::Response",
           success?:         success,
           parsed_response:  body,
           code:             code,
           message:          message)
  end

  # ─── fetch_price ───────────────────────────────────────────────────────────

  describe "#fetch_price" do
    context "when the API responds successfully" do
      before do
        allow(HTTParty).to receive(:get).and_return(stub_http(success: true))
      end

      it "returns the USD price as a Float" do
        expect(described_class.fetch_price(coin_id)).to eq(50_000.0)
      end

      it "calls the correct CoinGecko endpoint" do
        expect(HTTParty).to receive(:get).with(
          "#{CoinGeckoService::BASE_URL}/simple/price",
          hash_including(
            query:   { ids: coin_id, vs_currencies: "usd" },
            headers: { "x-cg-demo-api-key" => CoinGeckoService::API_KEY }
          )
        ).and_return(stub_http(success: true))

        described_class.fetch_price(coin_id)
      end
    end

    context "when the API returns a non-2xx status" do
      before do
        allow(HTTParty).to receive(:get)
          .and_return(stub_http(success: false, code: 429, message: "Too Many Requests"))
      end

      it "raises CoinGeckoService::Error" do
        expect { described_class.fetch_price(coin_id) }
          .to raise_error(CoinGeckoService::Error, /HTTP 429/)
      end
    end

    context "when the coin is absent from the response body" do
      before do
        allow(HTTParty).to receive(:get)
          .and_return(stub_http(success: true, body: {}))
      end

      it "raises CoinGeckoService::Error with a descriptive message" do
        expect { described_class.fetch_price(coin_id) }
          .to raise_error(CoinGeckoService::Error, /No price data returned for 'bitcoin'/)
      end
    end

    context "when a network timeout occurs" do
      before do
        allow(HTTParty).to receive(:get).and_raise(Net::OpenTimeout, "execution expired")
      end

      it "propagates the timeout exception" do
        expect { described_class.fetch_price(coin_id) }
          .to raise_error(Net::OpenTimeout)
      end
    end
  end
end
