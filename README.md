# Creative Tees — Wear Your Words

A white-label e-commerce platform for text-based t-shirt designs. Your job is the words. The platform handles everything else.

![Homepage](docs/screenshots/homepage.png)

---

## Table of Contents

- [Why](#why)
- [How It Works](#how-it-works)
- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Quick Start](#quick-start)
- [White-Label Configuration](#white-label-configuration)
- [Deployment](#deployment)
- [Architecture](#architecture)
- [License](#license)

## Why

Most t-shirt stores need a graphic designer. This one doesn't.

**The creative product is the words themselves** — clever phrases, puns, one-liners, and titles printed on quality blanks via print-on-demand. No inventory, no upfront costs, no Photoshop.

- **Zero inventory** — Print-on-demand via Printify. Products printed when ordered.
- **White-label** — One codebase, infinite brands. Change a YAML file, get a different store.
- **Own everything** — No vendor lock-in. No Shopify fees. Deploy anywhere.
- **Longevity** — Built on Rails, which has been thriving since 2004. This code will outlast trends.

## How It Works

### The T-Shirt Preview System

Every product renders as a **pure SVG t-shirt silhouette** with text auto-sized to fit the chest area. No images, no external assets — just vector math and Arial.

1. **Browse** — Product cards show bold text on white (the art IS the words)
2. **Hover** — The card crossfades to reveal the t-shirt silhouette with text on the chest
3. **Detail** — Product page always shows the full t-shirt preview
4. **Create** — Admin Quick Tester lets you type text and see it on a tee instantly

The text auto-sizing is powered by a Stimulus controller that uses `getBBox()` to measure SVG text and iteratively finds the largest font size that fits within the chest area bounds.

### The Business Flow

```
Creator types a pun → Preview on tee → Save as product → Customer browses
→ Adds to cart → Stripe checkout → Printify prints & ships → Done
```

## Features

| Feature | Description |
|---------|-------------|
| **Product Catalog** | Browse, search, filter by collection, sort by price/newest/popular |
| **T-Shirt Previews** | SVG silhouettes with auto-sized text, hover-to-reveal interaction |
| **Admin Quick Tester** | Type text, see it on a tee live, save as draft or publish instantly |
| **Slug-based URLs** | Clean URLs like `/products/ship-it`, auto-generated from title |
| **Stripe Checkout** | Hosted checkout — you never touch card data |
| **Printify Fulfillment** | Orders auto-submitted for printing and global shipping |
| **Collections** | Organize designs into groups (Tech Humor, Sarcastic, Motivational) |
| **Full-text Search** | PostgreSQL-powered search across titles, taglines, descriptions |
| **Shopping Cart** | Session-based cart with quantity management |
| **Order Tracking** | Status flow: pending → paid → in_production → shipped → delivered |
| **Reviews & Ratings** | Customers can rate and review products |
| **Favorites** | Wishlist functionality for logged-in users |
| **Discount Codes** | Percentage or fixed-amount coupons with expiry and usage limits |
| **Referral Program** | Refer friends, both get a discount |
| **Webhook Processing** | Real-time updates from Stripe (payments) and Printify (fulfillment) |
| **Email Notifications** | Order confirmation, shipment tracking, delivery, password reset |
| **Admin Dashboard** | Manage products, collections, orders, discounts, reviews |
| **White-Label** | Entire brand configurable via one YAML file |

## Screenshots

### Product Catalog
Text-forward cards in a clean grid. The words are the product.

![Product Grid](docs/screenshots/product-grid.png)

### Hover to Reveal
Hover any card to see the t-shirt silhouette with text on the chest.

![Hover Interaction](docs/screenshots/product-hover.png)

### Product Detail
Full t-shirt preview with size/color selection and slug-based URL.

![Product Detail](docs/screenshots/product-detail.png)

### Admin Quick Tester
Type a pun, see it on a tee instantly. Auto-generated slug, save as draft or publish.

![Admin Tester](docs/screenshots/admin-tester.png)

## Tech Stack

| Technology | Purpose |
|-----------|---------|
| **Ruby 3.3** + **Rails 8.1** | Framework — own the code, no abstraction tax |
| **Hotwire** (Turbo + Stimulus) | SPA-like UX without a JS framework |
| **Tailwind CSS v4** | Utility-first styling |
| **PostgreSQL 16** | Database + full-text search via pg_search |
| **Stripe** | Payment processing (hosted checkout) |
| **Printify** | Print-on-demand fulfillment |
| **Solid Queue** | Background jobs — no Redis needed |
| **Solid Cache** | Caching — no Redis needed |
| **Solid Cable** | WebSockets — no Redis needed |

### What We Don't Use (And Why)

- **No Devise** — Rails 8 auth generator is sufficient
- **No Redis** — Solid Queue/Cache/Cable use the database
- **No Elasticsearch** — PostgreSQL full-text search handles it
- **No React/Vue/Angular** — Hotwire provides everything we need
- **No ActiveAdmin** — Custom admin panel, same stack, full control

## Quick Start

```bash
# Prerequisites: Ruby 3.3+, PostgreSQL 16+
git clone https://github.com/stussysenik/creative-t-shirts.git
cd creative-t-shirts

bin/setup    # Install gems, create database, run seeds
bin/dev      # Start Rails server + Tailwind watcher
```

Visit `http://localhost:3000`

### Demo Accounts

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@creativetees.com | password123 |
| Customer | customer@creativetees.com | password123 |

### Credentials

Copy `.env.local.example` to `.env.local`, or use Rails credentials:

```bash
bin/rails credentials:edit
```

```yaml
stripe:
  secret_key: sk_test_...
  publishable_key: pk_test_...
  webhook_secret: whsec_...

printify:
  api_token: your_printify_token
  shop_id: your_shop_id
  webhook_secret: your_webhook_secret
```

## White-Label Configuration

Edit `config/white_label.yml` to rebrand the entire store. No code changes needed.

```yaml
brand:
  name: "Your Brand"
  tagline: "Your Tagline"
  description: "Your description."

theme:
  primary_color: "#1a1a2e"
  secondary_color: "#e94560"
  font_family: "Inter"
  tee_font_family: "Arial, Helvetica, sans-serif"

store:
  currency: "USD"
  free_shipping_threshold_cents: 7500
```

| Section | What it controls |
|---------|-----------------|
| `brand` | Name, tagline, description, support email, logo |
| `theme` | Colors, fonts (UI + t-shirt), border radius |
| `social` | Instagram, Twitter, TikTok links |
| `seo` | Default title, description, OG image |
| `store` | Currency, shipping thresholds, cart limits |
| `referral` | Enable/disable, discount percentages |

## Deployment

### Fly.io (Recommended)

```bash
fly launch           # Creates app + PostgreSQL
fly secrets set RAILS_MASTER_KEY=$(cat config/master.key)
fly deploy           # Build and deploy
fly ssh console -C "bin/rails db:seed"  # Seed demo data
```

### Docker / Kamal

```bash
docker build -t creative-tees .
docker run -d -p 80:80 \
  -e RAILS_MASTER_KEY=<value from config/master.key> \
  creative-tees
```

Or with Kamal:

```bash
kamal setup
```

## Architecture

```
app/
  controllers/        # 24 controllers (10 storefront, 7 admin, 2 webhooks)
  models/             # 15 models (Product, Variant, Order, User, etc.)
  services/           # 7 service objects (CartService, OrderCreator, Stripe::*, Printify::*)
  views/
    shared/
      _tee_preview    # Reusable SVG t-shirt partial
    products/
      _card           # Hover interaction: text → tee crossfade
  javascript/
    controllers/
      tee_text        # Stimulus: auto-sizes text to fit t-shirt chest area
      variant_selector # Stimulus: size/color variant selection
config/
  white_label.yml     # Entire brand in one file
  routes.rb           # RESTful resources
```

### Key Design Decisions

- **SVG over images** — T-shirt previews are pure SVG. No image generation, no external service, instant rendering.
- **Stimulus over React** — One 150-line controller handles all text auto-sizing. No build step, no hydration.
- **Config over code** — Brand changes are YAML edits. No deploys needed to rebrand.
- **Database over Redis** — Solid Queue/Cache/Cable keep the infrastructure minimal.

## License

Proprietary. All rights reserved.
