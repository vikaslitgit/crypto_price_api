# Crypto Price API

A production-ready Rails 7 API that fetches and serves cryptocurrency prices using a **background job + cache-first strategy**. The system ensures high availability by serving the last known price even when the external API is unavailable.

---

## 🚀 Features

* Fetches crypto prices from CoinGecko
* Background processing using Sidekiq + Cron (every 60 seconds)
* Cache-first API response with DB fallback
* Fault-tolerant design (handles external API failures gracefully)
* Lightweight dashboard for real-time visualization (bonus)
* Full RSpec test coverage (models, services, jobs, requests)

---

## 🧠 Architecture Overview

```text
Client (Dashboard / API Consumer)
        │
        ▼
GET /prices/:symbol
        │
        ▼
Rails Controller
        │
        ├── Cache (fast path)
        ▼
PostgreSQL (fallback)
        ▲
        │
Background Job (Sidekiq + Cron)
        │
        ▼
CoinGecko API
```

---

## 🛠 Tech Stack

* **Backend:** Ruby on Rails 7 (API)
* **Language:** Ruby 3.2.1
* **Database:** PostgreSQL
* **Background Jobs:** Sidekiq
* **Scheduling:** sidekiq-cron
* **Caching:** Rails.cache (Memory/Redis)
* **Queue Store:** Redis
* **HTTP Client:** HTTParty
* **Testing:** RSpec + FactoryBot

---

## ⚙️ Environment Variables

Create a `.env` file in the root:

```env
DATABASE_URL=postgresql://localhost/crypto_price_api_development
REDIS_URL=redis://localhost:6379/0

COINGECKO_API_KEY=your_api_key_here
COINGECKO_BASE_URL=https://api.coingecko.com/api/v3
```

---

## 🧪 Setup & Installation

```bash
git clone <repo-url>
cd crypto_price_api

bundle install

rails db:create db:migrate
```

---

## ▶️ Running the Application

Run all services:

```bash
# Rails server
rails s -p 3000

# Sidekiq worker (with cron)
bundle exec sidekiq -C config/sidekiq.yml

# Redis (if not already running)
redis-server
```

---

## 📡 API Reference

### GET `/prices/:symbol`

Fetch latest price for a cryptocurrency.

#### Example

```bash
curl http://localhost:3000/prices/bitcoin
```

#### Response

```json
{
  "symbol": "bitcoin",
  "price_usd": 68432.15,
  "fetched_at": "2024-05-11T09:45:00Z"
}
```

---

## 🔄 Background Job

* Runs every **60 seconds**
* Fetches prices from CoinGecko
* Stores results in DB
* Updates cache

---

## 🧯 Fault Tolerance

* API failures are **gracefully handled**
* Last known price is always served
* No request depends on live external API

---

## ⚡ Caching Strategy

* Cache-first response (`Rails.cache`)
* DB fallback if cache miss
* Cache expiry: ~2 minutes

---

## 📊 Dashboard (Bonus Feature)

Accessible at: `/`

Features:

* Real-time price visualization
* Live vs Cached indicators
* Auto-refresh aligned with job schedule
* Activity log for system observability

> Demonstrates full system flow: Job → Cache → API → UI

---

## 🧪 Running Tests

```bash
bundle exec rspec
```

---

## 📁 Project Structure

```text
app/
  controllers/
  jobs/
  models/
  services/

config/
  sidekiq.yml
  routes.rb

spec/
  models/
  services/
  jobs/
  requests/
  factories/
```

---

## 🧾 Key Design Decisions

* **Decoupled external API calls** via service layer
* **Background jobs** to avoid request latency
* **Cache-first strategy** for performance
* **Graceful fallback** for reliability
* **Thin controllers, fat services/jobs**

---

## 📌 Future Improvements

* Support multiple coins dynamically
* Add Redis-based caching in production
* Rate limiting for API endpoint
* Authentication layer (if exposed publicly)

---

## ## 🤖 AI Usage & Prompts

This project was developed with assistance from AI tools, primarily for accelerating implementation and validating design approaches. All prompts were iterative and guided by manual decisions.

---

### 1. Initial Setup (ChatGPT + Manual Work)

The base Rails application setup was done manually along with guidance from ChatGPT.

This included:

* Creating the Rails API application
* Setting up PostgreSQL
* Configuring Redis and Sidekiq
* Adding Sidekiq-Cron for scheduling
* Installing and configuring RSpec + FactoryBot

---

### 2. Feature Implementation (Antigravity)

Once the setup was ready, the core feature was implemented with Copilot using the following prompt:

> "I need to build a small Rails API that fetches crypto prices from CoinGecko..
>
> Use a background job (Sidekiq) to fetch prices periodically for a set of coins and store in the db and cache.
>
> Expose an API endpoint `/prices/:symbol` that returns the latest available price.
>
> Implement a cache-first approach using Rails.cache, and fall back to the database if cache is missing.
>
> Use a service object to handle external API calls.
>
> Ensure proper error handling so that if the external API fails, the system continues to serve the last stored value.
>
> Keep the code clean and modular with separation of concerns (controller, service, job, model)."

---

### 3. Dashboard UI  (Antigravity)
  Create a simple responsive dashboard UI (HTML, CSS, JS) for crypto prices.
---

### 3. Test Case Generation (Antigravity)

To ensure correctness and reliability, test cases were generated with guidance:

> *"Write RSpec tests for the crypto price feature covering model validations, service behavior (including API success and failure), background job execution, caching behavior, and API responses.
> Mock external API calls and ensure fallback scenarios are tested properly."*

---

### 4. README & Documentation (Antigravity)

Documentation was refined with the help of AI:

> *"Generate a clean and well-structured README for this Rails API project.
> Include architecture overview, setup steps, environment configuration, API usage, background job explanation, and key design decisions.
> Keep it concise and production-ready."*

---

All generated outputs were reviewed, modified, and aligned with the intended system design.
