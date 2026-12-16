<p align="center">
  <img src="docs/design/brand/lolys.jpeg" alt="Lolys' Accessories &amp; Home — bows, pearls and gifts in cream and blush" width="200" />
</p>

<h1 align="center">Lolys' Accessories &amp; Home</h1>

<p align="center">
  <strong>أشياء لطيفة لأسلوبك ومساحتك</strong><br />
  <em>Cute things for your style &amp; space</em>
</p>

<p align="center">
  A bilingual shop for accessories and homeware in Egypt, built with React, TypeScript, Supabase and Cloudflare Pages.
</p>

<p align="center">
  <a href="#local-development">Local setup</a> ·
  <a href="docs/project/Finale.md">Portfolio</a> ·
  <a href="docs/project/architecture.md">Architecture</a> ·
  <a href="docs/README.md">Documentation</a> ·
  <a href="roadmap.md">Roadmap</a>
</p>

Customers can shop in Arabic or English, save delivery details and track orders.
For InstaPay purchases, the shop owner approves the order before the customer
receives payment instructions. The owner checks the receipt against the transfer
before shipping. The store also supports cash on delivery.

## Storefront and admin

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

[More screenshots](docs/qa/rtl/) · [Order workflow](docs/design/diagrams/order-instapay-workflow.svg) · [Forecasting model card](docs/analytics/model-card.md)

## Repository guide

| Directory                                               | Contents                                                                       |
| ------------------------------------------------------- | ------------------------------------------------------------------------------ |
| [src](src/)                                             | React and TypeScript storefront, administration, translations and shared UI    |
| [public](public/)                                       | Fonts, brand assets and Cloudflare Pages headers and redirects                 |
| [supabase](supabase/)                                   | PostgreSQL migrations, access policies, database tests and local configuration |
| [analytics](analytics/)                                 | Python demand forecasting and model evaluation                                 |
| [e2e](e2e/) and [perf](perf/)                           | Browser, accessibility, security and load tests                                |
| [scripts](scripts/) and [workflows](.github/workflows/) | Build checks, maintenance tools and GitHub Actions                             |
| [docs](docs/README.md)                                  | Specifications, architecture, owner guides and project history                 |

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

## Verification

Run the local verification suites before opening a pull request:

```sh
npm run verify           # All 12 gates: migrations, SQL, tokens, supply-chain, i18n, lint, format, TS, unit, build, secrets, bundle
npm run roadmap:check    # Validate roadmap task structure and dependencies
npm run analytics:test   # Python 3.12 pytest + Ruff lint/format
npm run test:e2e         # Full Playwright browser suite (requires local Supabase stack)
```

## Operations and contributions

- **Store operations** · [Weekly checklist](docs/runbooks/weekly.md) · [Runbooks](docs/runbooks/README.md) · [Launch checklist](docs/launch-checklist.md)
- **Security** · [Report a concern](SECURITY.md) · [Security model](docs/spec/security-model.md) · [Database contract](docs/spec/database-contract.md)
- **Development** · [Engineering commands](scripts/README.md) · [Roadmap](roadmap.md) · [Progress report](docs/project/progress.md)

The owner reported real orders and successful hosted feature checks. Forecasting
requires sufficient sales history, backtesting and owner approval.
See the [portfolio](docs/project/Finale.md) for the delivery record and
[PR #72](https://github.com/HassanG04/ecommerce-lolys-shop/pull/72) for the consolidated verification.
