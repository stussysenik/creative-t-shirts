# T-Shirt Visual Preview & Pun Tester

**Date:** 2026-04-03
**Status:** Approved

## Context

Creative Tees currently displays products as text on colored backgrounds — the product cards and detail pages show the title/tagline as plain text in a colored box. There's no visual indication that the customer is buying a **t-shirt**. The creator (admin) also lacks a fast way to test new text/puns on a t-shirt preview before publishing.

This spec adds visual t-shirt rendering across the storefront and an admin "pun tester" tool for rapid content creation.

## Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Font | Arial (system font) | Zero dependencies, universally available, clean and bold |
| Card default | White card with bold text | The art IS the text — foreground it |
| Card hover | SVG t-shirt silhouette | Shows the physical product without cluttering the browse experience |
| Detail page | SVG t-shirt always visible | Product page should always show what you're buying |
| Text sizing | Stimulus auto-sizer controller | Scales font to fit the t-shirt chest area dynamically |
| Pun tester | Admin tool at `/admin/tester` | Creator-focused, fast iteration: type → preview → save as draft |
| Slugs | Already implemented | `Product#slug` exists with auto-generation and unique index |

## Architecture

### 1. Reusable T-Shirt SVG Partial

**File:** `app/views/shared/_tee_preview.html.erb`

A single ERB partial that renders the SVG t-shirt silhouette with text. Used across:
- Product cards (hover state)
- Product detail page (always visible)
- Admin tester (live preview)

**Parameters:**
- `text` (String) — the text to display on the t-shirt
- `size` (Symbol) — `:sm`, `:md`, `:lg` — controls the container size
- `color` (String, optional) — t-shirt color hex, defaults to white

The SVG is a hand-crafted vector silhouette of a crew-neck t-shirt with:
- Body outline with rounded bottom
- Collar V-shape
- Sleeve seams (dashed lines)
- A defined "chest area" where text renders (roughly 60% width, upper-center)

### 2. Stimulus Tee Text Controller

**File:** `app/javascript/controllers/tee_text_controller.js`

Handles dynamic text sizing using the "fit text to container" pattern:

```
Algorithm:
1. Start with max font size (e.g., 48px for :lg, 28px for :sm)
2. Render text into a hidden measurement element
3. Measure with getBoundingClientRect()
4. If text overflows chest area bounds, reduce font size by 1px
5. Repeat until text fits
6. Apply line breaks at natural word boundaries when text wraps
```

**Stimulus targets:**
- `text` — the text element inside the SVG
- `container` — the chest area boundary

**Stimulus values:**
- `text` — the raw text string
- `maxSize` — maximum font size in px (48 for `:lg`, 28 for `:sm`)
- `minSize` — minimum font size floor (default: 10px — prevents unreadable text)

**Text source:** Uses `tagline || title` for display text, matching existing behavior in `_card.html.erb` and `show.html.erb`.

### 3. Product Card Update

**File:** `app/views/products/_card.html.erb`

Current state: single view with text in a colored box.

New state: two-layer card with CSS transition:
- **Default layer:** white background, bold Arial text centered (the creative content)
- **Hover layer:** SVG t-shirt silhouette via `_tee_preview` partial (the physical product)
- **Transition:** 350ms opacity crossfade

```
.card-text-view    → opacity: 1 → 0 on hover
.card-tee-view     → opacity: 0 → 1 on hover
```

### 4. Product Detail Page Update

**File:** `app/views/products/show.html.erb`

Replace the current text-in-a-box with the `_tee_preview` partial at `:lg` size. The t-shirt is always visible on the detail page — no hover state needed.

Show the product slug as a subtle badge below the title for reference.

### 5. Admin Pun Tester

**Route:** `GET /admin/tester` → `Admin::TesterController#show`
**Route:** `POST /admin/tester` → `Admin::TesterController#create`

**Controller:** `app/controllers/admin/tester_controller.rb`

**View:** `app/views/admin/tester/show.html.erb`

Two-column layout:
- **Left:** Form with fields: text (main input), auto-generated slug preview, price, collection selector, tagline (optional)
- **Right:** Live t-shirt preview using `_tee_preview` partial, updated in real-time via Stimulus

**Live preview flow:**
1. User types in the text input
2. Stimulus `tee-text` controller updates the SVG text in real-time (on `input` event)
3. Auto-sizer recalculates font size as text changes
4. Slug preview updates via `parameterize` equivalent in JS

**Save actions:**
- "Save as Draft" → creates Product with `status: :draft`, variants, and collections
- "Publish" → creates Product with `status: :active`

Both redirect to the admin product edit page for further refinement.

### 6. Font Configuration

**File:** `config/white_label.yml`

Add a `tee_font_family` under the theme section:

```yaml
theme:
  tee_font_family: "Arial, Helvetica, sans-serif"
```

This keeps the UI font (`font_family: "Inter"`) separate from the t-shirt text font. White-label stores can change either independently.

## Files to Create

| File | Purpose |
|------|---------|
| `app/views/shared/_tee_preview.html.erb` | Reusable SVG t-shirt partial |
| `app/javascript/controllers/tee_text_controller.js` | Text auto-sizing Stimulus controller |
| `app/controllers/admin/tester_controller.rb` | Admin tester controller |
| `app/views/admin/tester/show.html.erb` | Admin tester view |

## Files to Modify

| File | Change |
|------|--------|
| `app/views/products/_card.html.erb` | Add hover t-shirt layer |
| `app/views/products/show.html.erb` | Replace text-box with `_tee_preview` partial |
| `config/routes.rb` | Add `resource :tester, only: [:show, :create]` in admin namespace |
| `config/white_label.yml` | Add `tee_font_family` config |
| `app/views/layouts/admin.html.erb` | Add "Tester" nav link |

## No Database Changes

All rendering is computed from existing `Product#title` and `Product#tagline` fields. No new columns or migrations needed. The admin tester creates products using the existing `Product` model.

## Verification

1. **Product catalog:** Browse `/products` — cards show bold text, hover reveals t-shirt
2. **Product detail:** Click any product — t-shirt silhouette visible with text auto-sized
3. **Admin tester:** Visit `/admin/tester` — type text, see live preview, save as draft
4. **Text auto-sizing:** Test with short text ("SHIP IT") and long text ("I'M SILENTLY CORRECTING YOUR GRAMMAR") — both should fit cleanly
5. **Slug generation:** Type new text in admin tester — slug preview updates in real-time
6. **White-label:** Change `tee_font_family` in `white_label.yml` — t-shirt text font changes across all views
7. **Responsive:** Check card grid and detail page on mobile viewport widths
