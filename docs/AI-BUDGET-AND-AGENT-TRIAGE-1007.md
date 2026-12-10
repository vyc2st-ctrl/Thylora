# AI budget ($20/month) and agent triage worker — custody 1007

Chairman's words (custody `THY-Q-20261210-AMBASSADOR-CHAIRMAN-1007`, ledger 1007):
> "yes merge it and set the budget at $20 a month / if calling an ai model is needed let apply it"

## What changed (all read back)

| Item | Where | Readback |
|---|---|---|
| Merge | dashboard repo `master` 83b88d5, then 7560ff3 | Vercel READY; `storefront-dashboard-git-master-thylora.vercel.app/thylora.html` returns 200 with the Thylora page |
| Budget table | `thylora_ai_budget` row `THY-AI-BUDGET-MONTHLY` = **$20.00**, America/New_York month | read back: cap 20, set_by_custody 1007 |
| Budget meter | `thylora_ai_budget_status_v1()` sums every model attempt this month: actual cost first, else estimate, else a $0.05 charge for any call with no known price (never under-counts) | spent $0.0025, remaining $19.9975 |
| Router gate | `thylora-ai-router` v23: checks the budget before any model call; fails closed if unreadable; returns `BUDGET_CAP_REACHED` (402) at cap; now records Gemini real token usage and actual cost | deployed; unauthenticated POST → 401 |
| Gemini profile | model `gemini-flash-latest` (the name `gemini-2.5-flash` returns 404 on this key — that is why earlier Gemini attempts failed); price set to $0.50 / $3.00 per million (conservative) | read back |
| Agent worker | `thylora-agent-worker` v3 (cron `thylora-agent-triage-5min`, every 5 min, 2 tasks per run) | first real triage recorded, cost $0.00251 |
| Triage results | `thylora_agent_triage` (one verdict per task, chairman read only) + `thylora_agent_triage_summary_v1` | 1 row: "Under the Headline" Ep. 001 → NEEDS_CHAIRMAN |
| Agent heartbeat | `thylora_control_agent` THY-AGENT-MOTION last_action / last_evidence_at updated by each triage | "Triaged THY-AUTO-IDEA-THY-IDEA-UNDER-THE-HEADLINE-001 → NEEDS_CHAIRMAN" |
| Thylora | `thylora_os_context_v1()` now carries `ai_budget` and `agent_triage` (verdict counts, untriaged count, asks for the Chairman); `thylora-os` v2 tells the Chairman plainly when the cap is reached; `thylora.html` shows both cards | read back |

## Scheduled run proof
- 00:55 UTC cron run `succeeded`; it triaged THY-AUTO-IDEA-THY-IDEA-COLLECTIBLE-SHEET-SYSTEM-001 → CAN_ADVANCE_INTERNALLY ($0.004432, 991 in / 1312 out tokens).
- THY-AUTO-IDEA-THY-IDEA-THYLORA-APP-001 timed out twice (25 s, 45 s). Fix: `thylora_agent_triage_failures` counts failures; failing tasks go to the back of the line and are set aside after 3, so one stuck task cannot block the queue. They stay visible for review.

## How the money is protected
- Every model call through the router hits the budget gate first.
- The agent worker calls Gemini directly but checks the same meter first and **stops while less than $5 remains**, so Thylora can always answer the Chairman.
- Expected spend: about 500 waiting tasks × $0.0025–$0.0045 ≈ **$1.25–$2.25 one time** (about 21 hours at 2 tasks per 5 minutes), then the worker idles (`IDLE_NOTHING_TO_TRIAGE`). Thylora conversations are capped at $0.05 per reply.
- No card or billing setting was touched. The $20 is an internal ceiling; the provider bill is whatever Google charges for the calls actually made.

## What the worker does NOT do
It never changes a task's state (the completion guards stay in charge), never sends anything outside, never touches store, money movement, or publication. It only reads a task and writes a verdict: who must act and the exact ask.

## Stops still standing
Store, money movement, publication.

Checkout: custody `THY-Q-20261210-AMBASSADOR-CHECKOUT-1008`, ledger 1008, hash_ok, aligned.

— Rook Solin, Ambassador of Code, ErsatzReality Enterprise
