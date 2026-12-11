<p align="center">
  <img src="docs/design/brand/lolys.jpeg" alt="Lolys' Accessories &amp; Home — bows, pearls and gifts in cream and blush" width="380" />
</p>

<h1 align="center">Lolys' Accessories &amp; Home</h1>

<p align="center">
  <strong>أشياء لطيفة لأسلوبك ومساحتك</strong><br />
  <em>Cute things for your style &amp; space</em>
</p>

<p align="center">
  Arabic-first bilingual e-commerce storefront and owner-operated admin workspace for accessories and homeware in Egypt — featuring RTL/LTR layouts, warm cream/blush/cocoa themes, database-authoritative checkout, approval-first InstaPay payments, MFA-enforced admin controls, and a deterministic Python demand-forecasting pipeline.
</p>

<p align="center">
  <a href="#system--cloud-architecture">Architecture</a> ·
  <a href="#order--instapay-payment-workflow">Order Workflow</a> ·
  <a href="#product--ui-showcase">UI Showcase</a> ·
  <a href="#cicd-quality--security-pipeline">CI/CD Pipeline</a> ·
  <a href="#demand-forecasting--analytics-pipeline">Analytics Pipeline</a> ·
  <a href="#local-development">Local Setup</a> ·
  <a href="#documentation--runbooks">Runbooks</a>
</p>

<p align="center">
  <a href="roadmap.md">Roadmap</a> ·
  <a href="progress.md">Progress Report</a> ·
  <a href="Finale.md">Project Portfolio</a> ·
  <a href="details.md">Interview Study Guide</a> ·
  <a href="docs/spec/design-system.md">Design System</a> ·
  <a href="docs/spec/security-model.md">Security Model</a> ·
  <a href="docs/launch-checklist.md">Launch Checklist</a>
</p>

---

## Project Status

The bilingual storefront, checkout, customer account area, owner admin workspace, PostgreSQL contract, security controls, and Python analytics package are integrated on `main`. Recent merged milestones include:

- **Mobile performance & CI consolidation** — [PR #44](https://github.com/HassanG04/ecommerce-lolys-shop/pull/44) (21 October 2026)
- **Consolidated documentation & progress report** — [PR #45](https://github.com/HassanG04/ecommerce-lolys-shop/pull/45) (21 October 2026)
- **Resilient profile & admin-role schema-drift recovery** — [PR #55](https://github.com/HassanG04/ecommerce-lolys-shop/pull/55) (26 October 2026)
- **Complete email password-recovery flow** — [PR #62](https://github.com/HassanG04/ecommerce-lolys-shop/pull/62) (29 October 2026)

The owner reported real purchases, merchant admin onboarding, successful homepage editing, and all eleven hosted feature checks passing. The [project portfolio](Finale.md) records that acceptance and its limits. Production forecasting has a separate activation gate based on sales history, backtesting, and owner approval.

The [repository finalization record](docs/handoff/REPOSITORY-FINALIZATION-2026-12-11.md) tracks consolidation of the remaining repairs, CSV export, documentation, and dependency updates. See [progress.md](progress.md) and [roadmap.md](roadmap.md) for the task ledger and historical verification. Owner-controlled checklist items retain their recorded status until their individual evidence is supplied.

## Key Features

- **Bilingual Storefront (AR / EN)** — Arabic-first RTL layout with English LTR switching, self-hosted `Cairo` and `Aref Ruqaa` fonts, light ("cream & blush") and dark ("cocoa night") themes, accessible WCAG AA contrast, loading skeletons, and reduced-motion support.
- **Catalogue & Shopping Experience** — Category filtering, product search, favourites/wishlist, persistent cart, saved delivery addresses with validated 5-digit Egyptian postal codes, and order tracking timelines.
- **Database-Authoritative Checkout** — Row-locked `place_order()` transactions compute prices, stock, delivery fees, and order totals exclusively inside PostgreSQL to prevent overselling and client-side tampering.
- **Approval-First InstaPay & Cash on Delivery** — Owner reviews and approves InstaPay requests before payment instructions are revealed, unlocking a dynamically generated themed SVG QR code, private receipt uploads, and payment-gated fulfillment.
- **Owner Admin Workspace (MFA `aal2`)** — Manage products, categories, stock, delivery fees, orders, customers, payment review, audit logs, customer suggestions, notifications, wishlist demand, CSV exports, and bilingual homepage/policy/footer content with stale-revision conflict protection.
- **Deterministic Demand Analytics** — Privacy-safe Python time-series models, Egypt/Hijri calendar occasion reminders, rolling-origin backtests, and reorder views (owner-gated under T-9.13).

---

## System & Cloud Architecture

<p align="center">
  <img src="docs/design/diagrams/system-architecture.svg" alt="Lolys' Accessories &amp; Home System and Cloud Architecture diagram" width="100%" />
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

Cloud hosting and Supabase Cloud remain strictly owner-controlled. Agents never mutate hosted dashboards, production databases, or deployment secrets.

---

## Order & InstaPay Payment Workflow

The database is the sole authority for prices, delivery fees, stock levels, order totals, and payment transitions. When `require_order_approval` is enabled, InstaPay orders follow an **approval-first** state machine ([payment flow specification](docs/spec/payment-flow-change.md)):

<p align="center">
  <img src="docs/design/diagrams/order-instapay-workflow.svg" alt="Approval-first order and InstaPay payment swimlane workflow diagram" width="100%" />
</p>

1. **Checkout Request** — Customer submits a cart with a saved (or new) delivery address and required 5-digit Egyptian postal code.
2. **Row-Locked Hold (`place_order`)** — PostgreSQL locks referenced product rows (`SELECT ... FOR UPDATE` in product-ID order), validates stock (returning `ORD-007` on a last-unit race), snapshots prices/shipping, and holds inventory in `awaiting_approval` without revealing payment credentials (`PAY-007`).
3. **Owner Review (`aal2`)** — Owner approves via `admin_approve_order()` (setting the payment deadline and offering a prefilled WhatsApp `wa.me` link) or rejects via `admin_reject_order()` (cancelling and automatically restocking).
4. **Themed QR & Private Proof** — Once approved, `get_payment_instructions()` unlocks the configured recipient (`alaa.ahm9624@instapay`), pure-SVG `<ThemedQrCode>`, exact amount, and deadline. Customer uploads a magic-byte-validated, re-encoded receipt to the **private** proof bucket (`under_review`).
5. **Real Transfer Verification** — Owner verifies the actual bank/InstaPay notification (never trusting a screenshot alone) to mark `paid` or request resubmission (`rejected`).
6. **Guarded Fulfillment** — `orders_status_guard` blocks shipping or delivery of unpaid InstaPay orders (`ORD-015`). Once `paid`, the order proceeds through Egypt Post or the shop representative (`shipped` -> `delivered`).

---

## Product & UI Showcase

> **Note:** Captures below are repository QA snapshots rendered in Arabic RTL using seeded demonstration data (not live production catalogue photography). Full light and dark captures live in [`docs/qa/rtl/`](docs/qa/rtl/).

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/qa/rtl/01-home-light.png" alt="Arabic RTL Storefront in Light Theme" width="100%" /><br />
      <strong>Storefront Home — Cream &amp; Blush (Light · RTL)</strong>
    </td>
    <td align="center" width="50%">
      <img src="docs/qa/rtl/01-home-dark.png" alt="Arabic RTL Storefront in Cocoa Night Dark Theme" width="100%" /><br />
      <strong>Storefront Home — Cocoa Night (Dark · RTL)</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/qa/rtl/09-admin-dashboard-dark.png" alt="Admin Dashboard in Dark Theme" width="100%" /><br />
      <strong>Owner Admin Dashboard (MFA <code>aal2</code> · Dark)</strong>
    </td>
    <td align="center" width="50%">
      <img src="docs/qa/rtl/08-admin-products-light.png" alt="Admin Product Management in Light Theme" width="100%" /><br />
      <strong>Admin Product &amp; Inventory Management (Light)</strong>
    </td>
  </tr>
</table>

<details>
  <summary><strong>View more screens (Product Detail, Checkout, InstaPay Payment &amp; Orders)</strong></summary>
  <br />
  <table>
    <tr>
      <td align="center" width="50%">
        <img src="docs/qa/rtl/03-product-light.png" alt="Product Detail Page" width="100%" /><br />
        <strong>Product Detail Page (Light · RTL)</strong>
      </td>
      <td align="center" width="50%">
        <img src="docs/qa/rtl/05-checkout-dark.png" alt="Checkout with Saved Address" width="100%" /><br />
        <strong>Checkout &amp; Saved Address (Dark · RTL)</strong>
      </td>
    </tr>
    <tr>
      <td align="center" width="50%">
        <img src="docs/qa/rtl/06-instapay-dark.png" alt="InstaPay Payment Instructions" width="100%" /><br />
        <strong>Approval-Gated InstaPay Instructions (Dark)</strong>
      </td>
      <td align="center" width="50%">
        <img src="docs/qa/rtl/07-orders-light.png" alt="Customer Orders Timeline" width="100%" /><br />
        <strong>Customer Order Status Timeline (Light)</strong>
      </td>
    </tr>
  </table>
</details>

---

## CI/CD, Quality & Security Pipeline

Every pull request and `main` push runs through a zero-trust, SHA-pinned GitHub Actions matrix alongside strict branch protection and controlled release workflows:

<p align="center">
  <img src="docs/design/diagrams/cicd-security-pipeline.svg" alt="CI/CD Quality, Security and Deployment Pipeline diagram" width="100%" />
</p>

### Security & Data Invariants

- **Row-Level Security everywhere** — Every database table enforces RLS; no raw or dynamically concatenated SQL exists in application code.
- **Database-enforced admin MFA (`aal2`)** — Sensitive admin RPCs require verified `aal2` authenticator sessions; admin promotion occurs strictly via owner-run SQL.
- **Zero leaked secrets or raw errors** — Browser bundles receive only the public anon key and Turnstile site key. User-facing errors always map through Arabic/English [catalogue codes](docs/spec/error-codes.md).
- **Hardened image uploads** — Restricted to JPEG, PNG, and WebP with magic-byte verification, size caps, random filenames, and canvas re-encoding (stripping EXIF). Payment proofs live in a private storage bucket.
- **Append-only migrations** — Merged SQL migrations are immutable and guarded automatically in CI (`npm run check:migrations`).

Read [docs/spec/security-model.md](docs/spec/security-model.md) and [docs/spec/error-codes.md](docs/spec/error-codes.md) before modifying security-sensitive paths.

---

## Demand Forecasting & Analytics Pipeline

The `analytics/` package provides deterministic Python 3.12 time-series forecasting, descriptive insights, and Egyptian calendar occasion reminders — **without any LLM or generative AI in forecasting**.

<p align="center">
  <img src="docs/design/diagrams/analytics-forecast-pipeline.svg" alt="Demand Forecasting and Inventory Analytics Pipeline diagram" width="100%" />
</p>

### Forecasting Boundaries & Activation Gate

- **No LLM / GenAI & No Price Optimization** — Forecasts rely strictly on deterministic statistical, intermittent-demand, and gated baseline/GBM models. Revenue estimates multiply predicted units by historical average unit revenue; the owner controls all pricing and discounts.
- **No Temporal Leakage** — Wishlist demand counts are point-in-time snapshots shown separately in the admin workspace and are not leaked into historical training folds.
- **Readiness Thresholds** — Base forecast CSV export requires **>= 56 completed days** since the first qualifying sale and **>= 30 qualifying orders**. The optional gradient-boosting model is disabled by default and gated at **180 days and 30 active products**.
- **Manual-Only Execution (T-9.13 Hold)** — `.github/workflows/forecast.yml` runs strictly via manual `workflow_dispatch` using restricted TLS PostgreSQL roles (`ANALYTICS_DB_URL_STAGING` / `ANALYTICS_DB_URL_PRODUCTION`). Production forecasting stays on hold until real sales satisfy readiness gates and the owner approves activation under T-9.13. Synthetic tests verify software execution, not accuracy on live customers.

See the [model card](docs/analytics/model-card.md), [analytics operating guide](docs/runbooks/analytics.md), and [analytics plan](docs/spec/analytics-plan.md).

---

## Repository Layout

```text
.
├── .github/workflows/     # CI (9 jobs), Staging/Prod DB deploy, SAST, OWASP ZAP, Forecast, Keepalive
├── src/
│   ├── components/        # Reusable UI primitives, layout, ornaments, ThemedQrCode
│   ├── features/          # Feature-scoped modules (auth, catalog, cart, checkout, payments, admin, ...)
│   ├── i18n/              # Arabic (ar.json) and English (en.json) dictionaries
│   ├── lib/               # Supabase client boundary, error mapping, pure-TS QR encoder, env guards
│   ├── pages/             # Route-level storefront, account, checkout, pay, and policy pages
│   ├── styles/            # Documented design tokens (tokens.css), storefront & motion CSS
│   └── types/             # Generated Supabase TypeScript definitions (database.types.ts)
├── supabase/
│   ├── migrations/        # Append-only PostgreSQL schema, RLS, RPC, and storage migrations
│   └── tests/database/    # pgTAP security, permission, concurrency, and workflow suites
├── analytics/             # Deterministic Python 3.12 forecasting, backtesting, and insights package
├── e2e/                   # Playwright browser suites (storefront, admin, RTL, a11y, perf, security)
├── scripts/               # Repository quality gates, token/secret/bundle/supply-chain checks & tests
├── docs/
│   ├── adr/               # Architecture Decision Records (stack, bilingual, analytics)
│   ├── design/            # Brand assets, style references, and SVG architecture/workflow diagrams
│   ├── qa/                # Arabic copy review and RTL light/dark visual QA captures
│   ├── runbooks/          # Local dev, first-admin, backup/restore, monitoring, incident & weekly ops
│   └── spec/              # Authoritative contracts (DB, design system, security, errors, analytics)
├── roadmap.md             # Source of truth for scope, task dependencies, and acceptance criteria
└── progress.md            # Consolidated delivery, testing, and launch-readiness report
```

---

## Local Development

Use the Node version pinned in [`.nvmrc`](.nvmrc) (`24.21.0`). Never commit `.env*` files, private keys, or privileged credentials.

```sh
npm ci --ignore-scripts
```

### Frontend Preview

Configure an untracked `.env` from [`.env.example`](.env.example) with browser-safe public values (`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_TURNSTILE_SITE_KEY`). Never put a privileged database key in any `VITE_` variable.

```sh
npm run dev
```

Open the local Vite URL printed in the terminal. A development-only design-system kit is available at `/__kit` and is automatically stripped from production builds (`check:ui-build`).

### Optional Local Database Stack

For database migration, pgTAP, or E2E testing, start Docker and follow the [local development runbook](docs/runbooks/local-dev.md):

```sh
npm run db:start
npm run db:reset
npm run db:test
npm run db:test:concurrency
npm run db:types:check
```

The isolated local Supabase stack binds to ports `56321–56329` and never targets Supabase Cloud. `db:reset` erases and re-seeds only that local disposable stack.

---

## Verification

Run the local verification suites before opening a pull request:

```sh
npm run verify           # All 12 gates: migrations, SQL, tokens, supply-chain, i18n, lint, format, TS, unit, build, secrets, bundle
npm run roadmap:check    # Validate roadmap task structure and dependencies
npm run analytics:test   # Python 3.12 pytest + Ruff lint/format
npm run test:e2e         # Full Playwright browser suite (requires local Supabase stack)
```

### Dated Verification Snapshot (`51cad50` / `main` `13d9b86`, 21 October 2026)

- **All 12 `npm run verify` gates passed** — 890 application tests and 204 tooling tests passing (0 failures).
- **Playwright browser suite** — 106 tests passing across storefront, admin, RTL/LTR, accessibility, security, and performance (0 failures, 0 skips).
- **Initial JS bundle budget** — `199,741 / 200,000` gzip bytes.
- **Local throttled-mobile LCP** — `2,256 ms` (home) and `2,220 ms` (category) measured against a local test build at 1.6 Mbps, 100 ms latency, and 2× CPU throttling (not live-site field telemetry).
- **Remote GitHub Actions CI** — All 9 jobs (`db`, `analytics`, `build`, `e2e`, `unit`, `static`, `roadmap`, `secrets`, `sast`) passed in [CI run 39600738034](https://github.com/HassanG04/ecommerce-lolys-shop/actions/runs/39600738034).

---

## Documentation & Runbooks

| Area             | References                                                                                                                                                                                                                                                   |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Core Specs**   | [Database Contract](docs/spec/database-contract.md) · [Security Model](docs/spec/security-model.md) · [Design System](docs/spec/design-system.md) · [Error Catalogue](docs/spec/error-codes.md) · [Payment Flow Amendment](docs/spec/payment-flow-change.md) |
| **Analytics**    | [Analytics Plan](docs/spec/analytics-plan.md) · [Model Card](docs/analytics/model-card.md) · [Analytics Operating Guide](docs/runbooks/analytics.md)                                                                                                         |
| **Operations**   | [Runbooks Index](docs/runbooks/README.md) · [Local Development](docs/runbooks/local-dev.md) · [First Admin](docs/runbooks/first-admin.md) · [Delivery Fees](docs/runbooks/delivery-fees.md) · [Weekly Operations](docs/runbooks/weekly.md)                   |
| **Launch Gates** | [Launch Checklist](docs/launch-checklist.md) · [Security Review](docs/security-review.md) · [Performance Report](docs/perf-report.md)                                                                                                                        |

### Owner-Controlled Launch Gates

The shop owner maintains the hosted acceptance evidence documented in [docs/launch-checklist.md](docs/launch-checklist.md). Business use is confirmed above; the following checklist remains the operational reference:

1. Hosted Cloudflare Turnstile hostnames, CAPTCHA enforcement, and auth abuse limits (T-2.12).
2. Owner security review and staging OWASP ZAP scan (T-7.09).
3. Production SMTP setup with real confirmation and password-recovery email checks (T-8.02).
4. Production Cloudflare Pages & Supabase Cloud configuration and SPA deep-link verification (T-8.03).
5. Real product catalogue, photography, categories, delivery fees, and InstaPay settings (T-8.04).
6. Two-device admin MFA onboarding and account recovery drill (T-8.09).
7. Documented soft launch with real COD and approval-first InstaPay orders (T-8.10).

For recurring dashboard, payment review, inventory reorder, backup, and incident checks, follow the [Weekly Operations Runbook](docs/runbooks/weekly.md).

---

## Contributing

Read [AGENTS.md](AGENTS.md), [roadmap.md](roadmap.md), and [progress.md](progress.md) before making changes. Work on a dedicated `agent/<task-id>-<slug>` branch, preserve all RLS/MFA/token/bundle invariants, run `npm run verify`, update `.agent-state/project-progress.md`, and submit a pull request for owner review. Agents do not push directly to `main`, merge pull requests, deploy production, or modify hosted dashboards.
