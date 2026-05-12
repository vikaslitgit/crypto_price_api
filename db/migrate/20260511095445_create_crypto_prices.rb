class CreateCryptoPrices < ActiveRecord::Migration[7.0]
  def change
    create_table :crypto_prices do |t|
      t.string :coin_id
      t.decimal :price_usd
      t.datetime :fetched_at

      t.timestamps
    end
  end
end
