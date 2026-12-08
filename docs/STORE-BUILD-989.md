# Store Build 989: from a stranger on our website to a paid, delivered product

Read from thylora-dash on Dec 8 2026 (custody 989). Every number below has a source query. Nothing here is invented.
Code: dashboard repo `vyc2st-ctrl/thylora-executive-dashboard`, PR #44.

## 1 · What the database already has (the commerce spine)

| Table | Rows | What it does | Who can read |
|---|---|---|---|
| `profiles` | 1 | One row per signed-in person (FK → `auth.users`) | Owner reads own; Chairman all |
| `thylora_user_roles` | 1 | Role per user | Owner reads own |
| `products` | 28 | THYLORA catalog (titles, rights, approval, privacy) | Public: only published + verified + cleared + public, which is **0 rows today** |
| `prices` / `product_variants` | 7 / 0 | Prices per product or membership plan | Chairman |
| `carts` / `cart_items` | 0 / 0 | Site-native cart | Owner reads own |
| `orders` / `order_items` | 1 / 1 | Order header and lines. The one row is `LS-TEST` $1.00 from Aug 21 | Owner reads own |
| `payments` / `refunds` | 1 / 0 | Provider payments and refunds | Chairman |
| `entitlements` / `downloads` | 1 / 0 | Generic access grants | Owner reads own |
| `thylora_store_product_readiness` | 19 | **Shopify** product gate: 10 readiness checks plus `active_allowed` | No policy (internal) |
| `thylora_product_entitlements` | 4 | Access granted by a paid Shopify order | Owner reads own |
| `thylora_entitlement_access_log` | 6 | First-open and re-open log | Owner reads own |
| `thylora_product_download_audit` | 3 | Download log | Owner reads own |
| `thylora_webhook_delivery_log` | 338 | Every Shopify webhook received | Internal |
| `thylora_shopify_fulfillment_reconciliation` | 3 | Delivered orders marked fulfilled in Shopify | Internal |
| `thylora_product_checkout_events` | 0 | Stripe checkout events (built, never used) | Internal |

**The path that works today:** Shopify checkout → `orders/paid` webhook (signature verified) → `thylora_product_entitlements` → protected reader at `thylora-library.vercel.app` → access log. This was proven end to end on Sep 16 (order #1004, $1.99).

## 2 · What the records show about sales

- **Paid orders received:** 5. One was a Shopify test, and the other 4 were bought by the store owner's own accounts (Sep 8 ×2, Sep 16, Nov 9). **No outside customer has bought yet.**
- **Shopping carts started:** 37 since Sep 9 (332 webhook deliveries). None became an order. Every one was rejected and lost because the cart webhook reaches the order handler.
- **Products cleared to sell:** 1 of 19 (Twelve Miles for Flour, $1.99).

## 3 · Gaps (fixed by held migration `db/held/989_commerce_gaps.sql`)

1. **Sign-up creates no profile:** 2 users, 1 profile. Carts, orders and entitlements need a profile. The migration adds a trigger and a backfill.
2. **Two catalogs that never meet:** `products` (28) and Shopify readiness (19) share 0 titles. The migration adds `external_product_id`, `shopify_handle`, `online_store_url` and `cover_url` to `products`.
3. **No user key** on `thylora_product_entitlements` or `thylora_product_checkout_events` (0 orphans today). The migration adds the foreign keys.
4. **Orders can't say their source or delivery state.** The migration adds `provider`, `provider_order_reference` and `fulfillment_state`.
5. **The website catalog already exists:** the public function `public_get_thylora_wares_v1`. The store page uses it and confirms each title against the live store's `/products.json`. No new function is needed.
6. **Lost carts.** The migration adds `thylora_cart_signals` (no personal data). The webhook change that writes to it is a held deploy.

The migration was validated on a throwaway Postgres 16. Apply it in the Supabase SQL editor when the Chairman says go.

## 4 · Customer dashboard features → the real columns

| Feature | Reads | Rule |
|---|---|---|
| Account overview | `profiles.display_name, account_state` and `thylora_user_roles.role` | Own row only (RLS exists) |
| What I own | `thylora_product_entitlements.external_product_id, state, granted_at` | Own rows only (RLS exists) |
| Open / re-open my titles | RPC `thylora_open_edf_v1` → `thylora_entitlement_access_log` | Refuses without an active entitlement |
| Order history | `orders.order_reference, state, payment_state, total_amount` + `order_items` | Own rows only (RLS exists) |
| Downloads | `thylora_product_download_audit` | Own rows only |
| Store catalog | `public_get_thylora_wares_v1()` (exists, public), and the title must also appear in the live store's `/products.json` | Cleared and live products only |
| Chairman: carts → orders | `thylora_cart_signals` (held), `thylora_webhook_delivery_log` | Chairman only |

The customer library at `thylora-library.vercel.app` already serves "what I own / open it". The store page links to it.

## 5 · Digital product production checklist (one title)

Each step has a doer and two checkers (Gate 3). It reads its pass/fail from `thylora_store_product_readiness`.

1. **Source complete** (`source_complete`): the final text or design, locked by SHA-256.
2. **Final artifact** (`final_artifact_complete`): no blank pages, and every page has content.
   - **Formats:**
     - PDF/A-2b for books and guides.
     - PNG at 300 dpi plus a print-ready PDF for printables.
     - EPUB 3 when the title is a reader edition.
     - The cover is PNG, 1600×2400 or larger.
3. **Product-specific visual** (`product_specific_visual_complete`): lived-in, not generic (L43).
4. **Visual preflight** (`visual_preflight_passed`): checked on phone and desktop.
5. **Rights** (`rights_passed`): every image, voice and likeness has a recorded license (L41).
6. **Delivery connected** (`delivery_connected`): the file is in the protected delivery store, bound to the Shopify product id.
7. **Checkout path** (`checkout_path_verified`): a real paid checkout reaches `orders/paid` and grants access.
8. **Re-access** (`reaccess_verified`): the buyer opens the title a second time.
9. **Mobile preview** (`mobile_preview_passed`).
10. **Chairman RELEASE:** only then does `active_allowed` become true.

**Delivery folder per title**

```
<SERIAL>/
  source/        locked source + sha256.txt
  customer/      <Title>.pdf  <Title>.epub  printables/*.png
  cover/         cover-1600x2400.png  alt-text.txt
  rights/        license records
  listing/       description.md  price.txt (USD)
```

**Description template**

```
<Title> — <one-line promise>
What it is: <format, pages/length, age>
Who it's for: <reader>
Inside: <3–5 concrete things>
Made in our world: <EdereAirah maker + world place> (EI)
Where it comes from: <source/record + where to verify> (L25)
After you buy: opens instantly in your THYLORA library; re-open anytime.
Price: $<USD>  ·  Serial: <SERIAL>
```

**Connecting checkout (Shopify):**
1. Create the product as a DRAFT.
2. Attach the file through the protected delivery store, not a public link.
3. Set the price in USD.
4. Record the Shopify product id in the readiness table.
5. Place one real order and watch `orders/paid` grant access.
6. Chairman RELEASE, then set the product ACTIVE.

## 6 · Day-by-day build (test each piece before the next)

| Day | Work | Test before moving on |
|---|---|---|
| 1 | Chairman applies migration 989 | The new signup trigger makes a profile; the profile backfill shows 2 of 2 accounts |
| 2 | Merge PR #44; the store page shows Twelve Miles from the backend | Page loads on phone; Buy opens the product on ersatzreality.com |
| 3 | Reconnect Shopify; route `carts/create` to `thylora_cart_signals` (held deploy) | A test cart appears as a signal |
| 4 | Finish 2nd title through checklist §5 (closest: *My Medicine Questions*, checkout and delivery already true) | All 10 readiness flags true |
| 5 | Chairman RELEASE → ACTIVE | One real order grants access and re-access |
| 6 | Titles 3–5 (Bramble Wick, The Handoff, The City That Needed More Power, The Last Match: delivery already true) | Each passes the 10 flags |
| 7 | Account page: order history + what I own (RLS reads above) | A buyer sees only their own rows |
| 8 | Refund test on one real order | `refunds` row + entitlement revoked |
| 9–10 | Titles 6–10 → ten sellable products (gate for the held Jordyn outreach) | 10 × `active_allowed=true` |
