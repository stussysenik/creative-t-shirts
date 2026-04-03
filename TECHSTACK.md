# Tech Stack

## Core

| Technology | Version | Purpose |
|-----------|---------|---------|
| Ruby | 3.3.6 | Language |
| Rails | 8.1 | Framework |
| PostgreSQL | 16 | Database |
| Hotwire (Turbo + Stimulus) | Built-in | Frontend interactivity |
| Tailwind CSS | v4 | Styling |
| Propshaft | Built-in | Asset pipeline |

## Integrations

| Service | Purpose |
|---------|---------|
| Stripe | Payment processing (hosted checkout) |
| Printify | Print-on-demand fulfillment |

## Key Gems

| Gem | Purpose | Why this one |
|-----|---------|-------------|
| `stripe` | Stripe API client | Official gem |
| `httpx` | HTTP client for Printify | Lightweight, HTTP/2, no Faraday bloat |
| `pagy` | Pagination | Fastest Ruby pagination gem |
| `pg_search` | Full-text search | Uses PostgreSQL native search, no Elasticsearch |
| `image_processing` | Image variants | ActiveStorage integration |
| `inline_svg` | SVG rendering | White-label logo theming |

## Infrastructure

| Component | Technology | Why |
|-----------|-----------|-----|
| Background Jobs | Solid Queue | Rails 8 default, no Redis needed |
| Caching | Solid Cache | Rails 8 default, no Redis needed |
| WebSockets | Solid Cable | Rails 8 default, no Redis needed |
| Auth | Rails 8 generator | Own the code, minimal |
| Deployment | Fly.io / Docker | Global edge, easy deploys |
| Email (dev) | letter_opener | Preview emails in browser |

## What We Don't Use (And Why)

- **No Devise** — Rails 8 auth generator is sufficient for 2 roles
- **No Redis** — Solid Queue/Cache/Cable use the database
- **No Elasticsearch** — pg_search with PostgreSQL full-text search
- **No Sidekiq** — Solid Queue is built into Rails 8
- **No ActiveAdmin** — Custom admin panel (~6 resources, same stack)
- **No React/Vue/Angular** — Hotwire provides SPA-like UX server-side
