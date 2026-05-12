class CryptoPrice < ApplicationRecord
  validates :coin_id, presence: true
  validates :price_usd, presence: true, numericality: { greater_than: 0 }
  validates :fetched_at, presence: true


  def self.latest_for(coin_id)
    where(coin_id: coin_id).order(fetched_at: :desc).first
  end

  scope :recent, -> { order(fetched_at: :desc) }
end
