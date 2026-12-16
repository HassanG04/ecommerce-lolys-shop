# Store architecture

[Project overview](../../README.md) · [Documentation](../README.md)

## System & Cloud Architecture

<p align="center">
  <img src="../design/diagrams/system-architecture.svg" alt="Lolys' Accessories &amp; Home System and Cloud Architecture diagram" width="100%" />
</p>

### Technology Stack & Cloud Responsibilities

| Layer / Service       | Technologies & Responsibilities                                                                                                                                                                        |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Frontend SPA**      | React 19, strict TypeScript, Vite 8, Tailwind CSS design tokens, React Router, TanStack Query, i18next, Zod, Recharts (`<= 200 KB` gzip initial JS budget)                                             |
| **Edge Hosting**      | Cloudflare Pages (static SPA delivery, deep-link redirects, strict CSP `_headers`) & Cloudflare Turnstile (fail-closed auth bot challenge)                                                             |
| **Backend & Data**    | Supabase Cloud — Auth (verification, recovery, TOTP MFA `aal2`), PostgreSQL (RLS on every table, authoritative RPCs, immutable audit logs), Storage (public catalogue/avatars, private payment proofs) |
| **Quality & CI/CD**   | GitHub Actions (9 parallel PR jobs), Vitest, Testing Library, Playwright, axe-core, pgTAP, Gitleaks `8.30.1`, Semgrep `1.179.0`, OWASP ZAP (staging only)                                              |
| **Analytics Package** | Python 3.12 (`NumPy`, `pandas`, `SciPy`, `psycopg`, `pytest`, `Ruff`) via restricted TLS read-only PostgreSQL roles                                                                                    |
| **Local Test Stack**  | Optional Docker + Supabase CLI isolated stack on ports `56321–56329` (never targets Supabase Cloud)                                                                                                    |

Cloud hosting and Supabase Cloud remain strictly owner-controlled. Only the owner may change hosted dashboards, production databases or deployment secrets.

---

## Order & InstaPay Payment Workflow

The database is the sole authority for prices, delivery fees, stock levels, order totals, and payment transitions. When `require_order_approval` is enabled, InstaPay orders follow an **approval-first** state machine ([payment flow specification](../spec/payment-flow-change.md)):

<p align="center">
  <img src="../design/diagrams/order-instapay-workflow.svg" alt="Approval-first order and InstaPay payment swimlane workflow diagram" width="100%" />
</p>

1. **Checkout Request** — Customer submits a cart with a saved (or new) delivery address and required 5-digit Egyptian postal code.
2. **Row-Locked Hold (`place_order`)** — PostgreSQL locks referenced product rows (`SELECT ... FOR UPDATE` in product-ID order), validates stock (returning `ORD-007` on a last-unit race), snapshots prices/shipping, and holds inventory in `awaiting_approval` without revealing payment credentials (`PAY-007`).
3. **Owner Review (`aal2`)** — Owner approves via `admin_approve_order()` (setting the payment deadline and offering a prefilled WhatsApp `wa.me` link) or rejects via `admin_reject_order()` (cancelling and automatically restocking).
4. **Themed QR & Private Proof** — Once approved, `get_payment_instructions()` unlocks the configured recipient (`alaa.ahm9624@instapay`), pure-SVG `<ThemedQrCode>`, exact amount, and deadline. Customer uploads a magic-byte-validated, re-encoded receipt to the **private** proof bucket (`under_review`).
5. **Real Transfer Verification** — Owner verifies the actual bank/InstaPay notification (never trusting a screenshot alone) to mark `paid` or request resubmission (`rejected`).
6. **Guarded Fulfillment** — `orders_status_guard` blocks shipping or delivery of unpaid InstaPay orders (`ORD-015`). Once `paid`, the order proceeds through Egypt Post or the shop representative (`shipped` -> `delivered`).

## CI/CD, Quality & Security Pipeline

GitHub Actions runs on pull requests and pushes to `main`. The [workflow definitions](../../.github/workflows/) specify the checks and release triggers.

<p align="center">
  <img src="../design/diagrams/cicd-security-pipeline.svg" alt="CI/CD Quality, Security and Deployment Pipeline diagram" width="100%" />
</p>

### Security & Data Invariants

- **Row-Level Security everywhere** — Every database table enforces RLS; no raw or dynamically concatenated SQL exists in application code.
- **Database-enforced admin MFA (`aal2`)** — Sensitive admin RPCs require verified `aal2` authenticator sessions; admin promotion occurs strictly via owner-run SQL.
- **Browser credentials and errors** — Browser bundles receive only the public anon key and Turnstile site key. User-facing errors always map through Arabic/English [catalogue codes](../spec/error-codes.md).
- **Hardened image uploads** — Restricted to JPEG, PNG, and WebP with magic-byte verification, size caps, random filenames, and canvas re-encoding (stripping EXIF). Payment proofs live in a private storage bucket.
- **Append-only migrations** — Merged SQL migrations are immutable and guarded automatically in CI (`npm run check:migrations`).

Read [docs/spec/security-model.md](../spec/security-model.md) and [docs/spec/error-codes.md](../spec/error-codes.md) before modifying security-sensitive paths.

---

## Demand Forecasting & Analytics Pipeline

The `analytics/` package provides deterministic Python 3.12 time-series forecasting, descriptive insights, and Egyptian calendar occasion reminders — **without any LLM or generative AI in forecasting**.

<p align="center">
  <img src="../design/diagrams/analytics-forecast-pipeline.svg" alt="Demand Forecasting and Inventory Analytics Pipeline diagram" width="100%" />
</p>

### Forecasting Boundaries & Activation Gate

- **No LLM / GenAI & No Price Optimization** — Forecasts rely strictly on deterministic statistical, intermittent-demand, and gated baseline/GBM models. Revenue estimates multiply predicted units by historical average unit revenue; the owner controls all pricing and discounts.
- **No Temporal Leakage** — Wishlist demand counts are point-in-time snapshots shown separately in the admin workspace and are not leaked into historical training folds.
- **Readiness Thresholds** — Base forecast CSV export requires **>= 56 completed days** since the first qualifying sale and **>= 30 qualifying orders**. The optional gradient-boosting model is disabled by default and gated at **180 days and 30 active products**.
- **Manual-Only Execution (T-9.13 Hold)** — `.github/workflows/forecast.yml` runs strictly via manual `workflow_dispatch` using restricted TLS PostgreSQL roles (`ANALYTICS_DB_URL_STAGING` / `ANALYTICS_DB_URL_PRODUCTION`). Production forecasting stays on hold until real sales satisfy readiness gates and the owner approves activation under T-9.13. Synthetic tests verify software execution, not accuracy on live customers.

See the [model card](../analytics/model-card.md), [analytics operating guide](../runbooks/analytics.md), and [analytics plan](../spec/analytics-plan.md).
