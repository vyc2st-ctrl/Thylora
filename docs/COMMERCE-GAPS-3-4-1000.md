# 989 GAP 3 and GAP 4 — fixed under Chairman authority (custody 1000, checkout 1001, Dec 9 2026)

Chairman, custody 1000: "you have the authority to fix the gaps without asking me."

## GAP 3 — buyer records with no key to the buyer
The held SQL proposed hard foreign keys to auth.users (ON DELETE RESTRICT). Not applied as written:
- a rejected entitlement insert rolls back the whole grant inside `thylora_commerce_ingest_order_event_v1`
  or `thylora_process_product_stripe_checkout_completed_v1` — paid, nothing delivered;
- RESTRICT would block deleting any account that owns a purchase.

Applied instead (migrations `thy_1000_commerce_gap3_buyer_key_watch`, `thy_1000_commerce_gap3_watch_row_key`):
- `thylora_commerce_buyer_key_alerts` (RLS on, Chairman read) — one row per buyer record whose user_id is not a real account;
- trigger `thylora_buyer_key_watch_1000` on `thylora_product_entitlements` and `thylora_product_checkout_events`; never rejects;
- view `thylora_commerce_buyer_key_orphans_v1` — orphans right now.

Writers checked: Shopify webhook v5 (alias user_id, alias table FKs to auth.users), pending-claim conversion (auth.users),
Stripe checkout (authenticated checkout user), Chairman delivery test (auth.uid()).

Readback: orphans 0; entitlements 4; probe (rolled back) — bad-id insert kept on both tables, one alert each, alert key recorded; 0 residue.

## GAP 4 — orders cannot say where they came from or whether they shipped
Migration `thy_1000_commerce_gap4_order_provider_fulfillment`: `orders.provider`, `provider_order_reference`, `fulfillment_state`,
all nullable, no default. Check allows NULL or unfulfilled / delivered / partially_delivered / refunded / cancelled.
The one existing order (LS-TEST, 2026-08-21, $1) stays NULL — not labelled "unfulfilled".

## Not done
- Thylora Talk v1: packet THY-BUILD-20261209-TALK-01 is not in the backend, any repo branch, or the carry.
- Ledger rows for custody 997–1001: ledger head is 996; session 01QFSqKT holds custody 997/998 and has not written their ledger rows.
