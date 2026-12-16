# Lolys' Accessories & Home: Engineering Roadmap

| | |
|---|---|
| Project | Lolys' Accessories & Home: an Arabic-first (RTL) online shop for accessories and home items in Egypt |
| Version | 1.1, updated 2026-10-07 (v1.0 created 2026-10-06) |
| Audience | Store owner, maintainers and contributors |
| Specs | `docs/spec/security-model.md`, `error-codes.md`, `database-contract.md`, `design-system.md`, `analytics-plan.md` (Appendix E) |
| Inputs | `docs/Accessories_Store_Project_Plan.docx`, `docs/db/initial-sql/*.sql`, `docs/spec/*`, `docs/design/*` (H-01 to H-04) |

**Contents:** 0 Navigation | 1 Rules | 2 Project snapshot | 3 Stack, environments, pipeline | 4 Repository blueprint | 5 Roadmap (Phases 0 to 9) | Appendices A to G

---

## 0. Using the roadmap

See the [project overview](README.md), [documentation library](docs/README.md) and [engineering commands](scripts/README.md). Run `npm run roadmap -- status` for the phase breakdown, `npm run roadmap:next` for the next available engineering task and `npm run roadmap:check` to validate dependencies and status records.

## 1. Rules

### 1.1 Non-negotiables

1. **RLS on every table** in `public`. Never disable it or add a policy broader than this roadmap states. Every new table ships with RLS, explicit grants and a pgTAP test.
2. **The browser never decides** prices, totals, fees, stock, roles or payment status. Orders are created only by `place_order()`; payments are confirmed only by an admin through `admin_review_payment()`.
3. **No raw SQL reachable by any user, ever.** No SQL console or query box in any UI. No dynamic SQL built by joining strings (use `format('%I', ...)`, `%L` or `USING` if unavoidable; `check:sql` blocks the rest). Admin edits use typed forms that call allow-listed updates or `rpc` functions.
4. **Admin power needs two factors.** Every admin policy and function requires an `aal2` session (MFA verified), checked in the database. Admins are created only by the owner with SQL; the UI never creates, promotes or demotes anyone.
5. **Auth messages are generic.** Never reveal whether an email exists or which field was wrong. Same wording and same behaviour for every login failure (AUTH-001) and for every sign-up, reset and resend (AUTH-010).
6. **No secrets** in the repo, logs, PR text or the built site. The Supabase secret (service-role) key is never used in `src/`, CI or analytics. Only the public key is in the browser. Local test scripts may use the local stack's key.
7. **Never read or print `.env*` values.** `.env.example` holds names only.
8. **Migrations are append-only** (1.3).
9. **Users never see raw error text.** Every failure shows an Arabic message plus a code from `docs/spec/error-codes.md` (and a reference id for unexpected errors). Details stay in logs.
10. **Uploads:** images only (JPEG, PNG, WebP; never SVG or HTML), size-capped, renamed, re-encoded in the browser. Payment proofs live in a private bucket.
11. **Do not weaken or delete tests, CI checks or security controls** to get green. Fix the cause or ask.
12. **Collect only name, phone and delivery location details.** No national ID numbers. Analytics never sees personal data.
13. **Production is the owner's.** No `supabase db push` or `--linked` command against staging or production without owner authorization. Deployment workflows are triggered by the human.

### 1.2 Permissions

| Level | Actions |
|---|---|
| **Contributor work** | Create or edit files inside the task's scope; add tests; run local commands; add small dev-only helper scripts; refactor inside touched files; update roadmap status and work log; open PRs |
| **Owner approval required** | Add or replace a dependency not listed in 3.1; change auth, session, MFA or error-mapping behaviour; change the DB schema beyond this roadmap; change design tokens or brand rules; add an external service; change CI gates; add a top-level folder; touch any **security-sensitive path** (`supabase/migrations/**`, `src/features/auth/**`, `src/features/admin/**`, `.github/workflows/**`, `public/_headers`, `docs/spec/security-model.md`), which also needs owner review |
| **Prohibited for contributors** | Push to `main`; merge PRs; edit a merged migration; commit secrets; disable RLS; run anything against staging or production; change GitHub, Cloudflare or Supabase dashboard settings |

### 1.3 Migration rules

- Create with `supabase migration new <snake_case_name>`. After a migration is merged to `main` it is never edited, deleted or renamed (CI blocks it, T-1.09).
- **Expand, migrate, contract.** Additive change in one PR; app code that uses it in a later PR; removal of old columns or code in a third PR, after nothing uses them.
- Every migration: RLS for new tables; explicit `grant` and `revoke` (start from zero); `security definer` functions set `search_path = public`; revoke `execute` from `public` and `anon` unless intended; pgTAP tests in the same PR; regenerate types.
- Check locally with `npm run db:reset && npm run db:test && npm run db:types`.
- No secrets and no real customer data in migrations or seed.

### 1.4 Code conventions

- TypeScript strict. No `any` (use `unknown` and narrow). No non-null `!` outside tests.
- Feature folders: `src/features/<name>/{api,components,hooks}`. Shared UI in `src/components/ui`. **No Supabase calls inside components**: only in `features/*/api.ts` or `src/lib`.
- Server state through TanStack Query (one `keys.ts` per feature). Global client state is only auth, cart, theme and language (ADR-0002).
- Forms: React Hook Form + Zod. Allow-list fields: a form sends only the fields its entity allows (`docs/spec/security-model.md` section 6).
- **Arabic first:** every string through i18n (`src/i18n/ar.json` and `en.json`, ADR-0002), language-dependent HTML lang/dir (Arabic RTL, English LTR), fonts self-hosted, Western digits. Phone numbers, emails, order numbers and codes render in `dir="ltr"` spans.
- **Errors:** only through `AppError` (`src/lib/errors.ts`). Show the Arabic message and its code. Never render `error.message`.
- **No HTML injection:** no `dangerouslySetInnerHTML`, `innerHTML`, `eval` or `new Function`. Descriptions are plain text. Image URLs come only from storage paths.
- Styling: Tailwind v4 utilities and tokens from `src/styles/tokens.css`. No hard-coded colors, radii or shadows. **Logical properties only** (`ms-`, `me-`, `ps-`, `pe-`, `text-start`).
- Money: format only with `formatEGP()` in `src/lib/format.ts`. The server is authoritative; client totals are estimates and labelled so.
- Accessibility: semantic HTML, labelled controls, visible focus, touch targets of 44px or more, WCAG AA contrast in both themes, `prefers-reduced-motion` respected.
- Tests sit next to the code (`*.test.ts(x)`). Test behaviour, mock only the network boundary (`src/lib/supabase`).
- No `console.log` in committed app code. CSV exports neutralise formulas.

### 1.5 Owner review

The owner approves production access, security-sensitive changes and product decisions without a documented default. Record blockers in Appendix G and link the relevant [decision record](docs/adr/owner-decisions.md). Keep reviews small by splitting large changes into separately testable tasks.

### 1.6 Definition of done (every task)

- [ ] Every "Done when" item is true and every "Verify" command passed.
- [ ] `npm run verify` passes (lint, typecheck, unit tests, build).
- [ ] Tests added or updated; DB changes include pgTAP tests; types regenerated.
- [ ] UI work checked in light and dark, at 360px and 1280px, in LTR and RTL.
- [ ] No secrets, no `.env` content, no stray `console.log`, no `TODO` without a task or H-xx id.
- [ ] Roadmap status and Work log updated; docs or ADR updated if behaviour or a decision changed.
- [ ] Security-sensitive paths: the PR names the SEC-xx controls touched and has owner review.
- [ ] CI is green on the PR.

### 1.7 Git and PR conventions

- Branch `feature/T-1.02-migrations`. Commits follow Conventional Commits: `feat(db): add orders table`. Types: `feat fix test docs chore ci refactor perf`. Scopes: `db app ui auth cart checkout orders admin dashboard i18n ci docs`.
- PR title: `T-1.02: Convert SQL files into migrations`. PR body from Appendix C. Keep PRs small.
- The owner squash-merges after CI is green, then the branch is deleted.

---

## 2. Project snapshot

### 2.1 Product

Visitors browse accessories by category, see stock status and fill a cart. Logged-in customers check out with cash on delivery and choose Egypt Post or the shop's representative. Admins manage products, stock, categories, orders and delivery fees, and watch revenue on a dashboard.

### 2.2 Locked decisions (change only through an ADR)

| ID | Decision |
|---|---|
| D-01 | Static single-page app (React + Vite) on Cloudflare Pages. No custom server. |
| D-02 | Supabase provides Postgres, Auth and Storage. Security is RLS plus `SECURITY DEFINER` functions. |
| D-03 | Roles `customer` and `admin`. Admins are created only by owner SQL; the UI can never create or promote one. Admin access requires MFA (`aal2`), enforced by the database. |
| D-04 | Orders only through `place_order()`. The server computes prices, fee and total and reserves stock; cancelling restocks. |
| D-05 | Payment: cash on delivery and InstaPay QR (customer uploads proof, an admin verifies). Each can be switched on or off in settings. Unpaid InstaPay orders expire (default 24 h) and restock. |
| D-06 | Delivery methods `egypt_post` and `representative`. Availability and fee per governorate in `delivery_fees`; no row means not available. |
| D-07 | Revenue = delivered orders. Booked = non-cancelled orders. Reporting days use `Africa/Cairo`. |
| D-08 | Environments: local (Supabase CLI), staging (second Supabase project), production. |
| D-09 | Design: the Lolys' brand (pink, cocoa brown, cream, gold) from the logo, with Shop-style pill controls and rounded image-first cards; light theme and "cocoa night" dark theme (`docs/spec/design-system.md`). |
| D-10 | Arabic-first interface with English support (ADR-0002 / OD-003). Saved language overrides device language; Arabic uses RTL, English LTR. Catalogue errors remain Arabic. |
| D-11 | Currency EGP; money is `numeric(10,2)`; Western digits. |
| D-12 | No raw SQL reachable by users: no SQL box in any UI, no dynamic SQL built by string joins. Admin edits use typed forms with allow-lists. |
| D-13 | Auth messages are generic and identical for known and unknown accounts. Cloudflare Turnstile protects sign-in, sign-up and reset. |
| D-14 | Every visible error has a code `AREA-NNN` and an Arabic message (`docs/spec/error-codes.md`); database errors carry the code in `hint`. |
| D-15 | Sensitive admin changes go to an append-only `audit_log`. |
| D-16 | Uploads: images only (no SVG), size-capped, re-encoded in the browser; payment proofs are private. |
| D-17 | Analytics: a scheduled Python job with least-privilege database roles, no personal data and no secret key. Forecasts are stored in the database and shown to the admin (`docs/spec/analytics-plan.md`). |
| D-18 | Development and staging use free tiers. The production plan tier is open decision O-11 (recommended: a paid Supabase plan, because real money and customer data are involved). |

### 2.3 Open decisions (use the default until the owner decides)

| ID | Decision | Default |
|---|---|---|
| O-02 | Arabic wording of the shop name for titles and text | Use the logo image and the Latin name "Lolys' Accessories & Home". |
| O-03 | Delivery fees and representative coverage | Nothing seeded. Dev data only. |
| O-04 | Auth email delivery | **Launch blocker.** Supabase's built-in email sender is limited to 2 emails per hour, so custom SMTP is required before launch (T-8.01, T-8.02). |
| O-05 | Email confirmation | On in production, and it must stay on so "Secure email change" asks both addresses. Off locally. |
| O-06 | Pending-order limit and InstaPay payment window | 3 pending orders per customer; 24 hours. |
| O-07 | Returns policy text (Arabic) | Placeholder paragraph. |
| O-08 | Custom domain | Use the `*.pages.dev` address. |
| O-09 | Error and uptime monitoring | External uptime check only; no client error upload at launch (decided in T-8.07). |
| O-10 | Pre-rendering for SEO | Not at launch. |
| O-11 | Supabase plan at launch | Recommended: a paid plan (backups, no pausing). Free tier for local, staging and development. |
| O-12 | InstaPay details: QR images, InstaPay address, who verifies and how fast | Placeholder QR; an admin verifies within 24 hours. |
| O-13 | Customer two-factor login | Optional and encouraged; mandatory only for admins. |
| O-14 | Data retention | Payment proofs deleted 90 days after delivery; audit log kept 2 years. The owner confirms with a legal professional. |
| O-15 | Brand color "simone" | Read as the cream/champagne shade from the logo. The owner confirms. |
| O-16 | Staff accounts with limited rights | Not at launch. |
| O-17 | Address form of the Arabic copy | Neutral or masculine imperatives; switch to feminine in one pass if the owner prefers. |

### 2.4 Human inputs (placeholders are used until provided)

| ID | Input | Where it goes |
|---|---|---|
| H-01 | The Shop style reference document (structure reference only) | `docs/design/shop-style-reference.md` |
| H-02 | The earlier frontend demo (visual prototype, not production code) | `docs/design/demo/` |
| H-03 | The Word plan, the six tested SQL files and the five spec files | `docs/Accessories_Store_Project_Plan.docx`, `docs/db/initial-sql/01_schema.sql` to `06_storage.sql`, `docs/spec/*.md` |
| H-04 | Logo files: the supplied PNG now; a transparent PNG or SVG and a square icon later | `docs/design/brand/` and `public/brand/` |
| H-05 | Real delivery fees: governorate x method | entered through the admin screen or runbook |
| H-06 | Product and category photos (WebP, about 200 KB each) | uploaded through the admin screen |
| H-07 | Accounts: GitHub repo, two Supabase projects, Cloudflare Pages project, Cloudflare Turnstile widget, SMTP provider | owner |
| H-08 | Docker installed on the development machine | owner |
| H-09 | Owner's GitHub username (for CODEOWNERS) | `.github/CODEOWNERS` |
| H-10 | InstaPay QR image(s) and the InstaPay address | uploaded through admin settings; placeholder until then |
| H-11 | Native-speaker review of the Arabic copy | `src/i18n/ar.json` (T-7.01) |
| H-12 | Privacy policy, terms and returns text, reviewed by a legal professional | Arabic pages (T-7.11) |
| H-13 | Authenticator app on the owner's phone, plus a second device for each admin | admin onboarding (T-8.09) |

### 2.5 Non-goals before launch

Online card payments, coupons or loyalty, product variants (sizes, colors), customer reviews, order e-mail notifications, native apps, staff roles, multi-currency, personalised recommendations, price optimisation.

---

## 3. Stack, environments, pipeline

### 3.1 Stack

Use the current stable major of each tool at project start. Record exact versions in `docs/adr/0001-stack.md`. Never bump a major version without an ADR.

| Concern | Choice |
|---|---|
| Language, tooling | TypeScript (strict), Node LTS pinned in `.nvmrc`, npm |
| Build, UI | Vite, React, Tailwind CSS v4, in-house UI kit (`src/components/ui`) |
| Fonts | Cairo (UI and body), optionally Aref Ruqaa (display accent); self-hosted woff2 |
| Routing, server state | React Router, TanStack Query |
| Forms, validation | React Hook Form, Zod |
| i18n | i18next, react-i18next (Arabic only at launch) |
| Backend client | `@supabase/supabase-js`; Supabase CLI for local stack, migrations, types and DB tests |
| Auth hardening | Supabase Auth with TOTP MFA (`aal2` enforced in the database); Cloudflare Turnstile CAPTCHA |
| Charts | Recharts, lazy-loaded in the admin chunk only |
| Tests | Vitest + Testing Library; Playwright + `@axe-core/playwright`; pgTAP through `supabase test db`; pytest for analytics |
| Quality | ESLint (typescript-eslint, react-hooks, jsx-a11y), Prettier; ruff for Python |
| Security tooling | Semgrep (OSS rules), gitleaks, OWASP ZAP baseline, Dependabot, `npm audit`; owner-run Claude Security scans in Claude Code |
| Analytics | Python 3.12; pandas or polars; Nixtla `statsforecast`; scikit-learn; LightGBM (optional, gated by ADR) |
| CI, hosting | GitHub Actions; Cloudflare Pages (Git integration) |

### 3.2 Environments and secrets

| Environment | Frontend | Supabase | Database changes applied by | Data |
|---|---|---|---|---|
| local | `npm run dev` (Vite) | `supabase start` (Docker) | developers, with `db:reset` | seed and test data |
| staging | Cloudflare Pages preview deployments (PR branches) | project #2 | `db-staging.yml` on merge to `main` | fake and synthetic data only |
| production | Cloudflare Pages production branch `main` | project #1 | the owner, by running `db-production.yml` | real data |

| Secret | Lives in | Who may see it |
|---|---|---|
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` (public key), `VITE_TURNSTILE_SITE_KEY` (public) | Cloudflare Pages env (Preview = staging, Production = production); `.env.local` locally | anyone (public by design; protected by RLS) |
| `SUPABASE_ACCESS_TOKEN`, `STAGING_PROJECT_REF`, `STAGING_DB_PASSWORD`, `PRODUCTION_PROJECT_REF`, `PRODUCTION_DB_PASSWORD` | GitHub Actions secrets | the owner only |
| `ANALYTICS_DB_URL_STAGING`, `ANALYTICS_DB_URL_PRODUCTION` (restricted analytics roles) | GitHub Actions secrets | the owner only |
| Turnstile secret key, SMTP credentials | Supabase dashboard only | the owner only |
| Service-role (secret) key | nowhere; this project never needs it | no one |

### 3.3 Pipeline

| Job or workflow | Trigger | What it does | Blocks merge |
|---|---|---|---|
| `static` | PR, `main` | `npm ci`, `lint`, `format:check`, `typecheck`, `check:i18n` | yes |
| `unit` | PR, `main` | `test:unit` with coverage thresholds (80% on `src/lib`) | yes |
| `build` | PR, `main` | `build`, `check:bundle`, `check:secrets` (repo and `dist/`) | yes |
| `roadmap` | PR, `main` | `roadmap:check` | yes |
| `secrets` | PR, `main` | gitleaks on the diff and history | yes (from T-0.12) |
| `db` | PR touching `supabase/**` or `src/types/**`; `main` | Supabase CLI via `supabase/setup-cli@v1`, `supabase start`, `db reset`, `supabase test db`, concurrency script, regenerate types and fail on diff, `check:migrations`, `check:sql` | yes (from T-1.09) |
| `e2e` | PR touching `src/**`, `e2e/**`, `supabase/**` | local stack, build, `vite preview`, Playwright, axe, security suite | yes (from T-4.07) |
| `sast` | PR, `main` | Semgrep with the project rules | yes (from T-7.06) |
| `analytics` | PR touching `analytics/**` | ruff, pytest | yes (from T-9.02) |
| `audit` | PR, weekly | `npm audit --audit-level=high --omit=dev`; Dependabot alerts | high and critical only |
| `forecast.yml` | weekly, manual | Python forecast job (T-9.08) | n/a |
| `zap.yml` | weekly, manual | OWASP ZAP baseline against staging (T-7.07) | n/a (findings are triaged) |
| `db-staging.yml` | push to `main` touching `supabase/migrations/**` | link staging, `supabase db push` | n/a |
| `db-production.yml` | `workflow_dispatch` only, input must be `PRODUCTION` | link production, `supabase db push` | n/a |
| Cloudflare Pages | Git integration | build command `npm run build`, output `dist`; production branch `main`; preview deployment per PR | n/a |

Workflow hardening: `permissions: contents: read` by default; pin third-party actions to a full commit SHA; cancel superseded runs on PRs; never echo secrets.

**Owner gate:** for PRs that touch security-sensitive paths, the owner runs the Claude Security skill ("Scan changes") in Claude Code before merging (T-7.09).

### 3.4 Release order

1. **DB change:** its own PR (additive migration + pgTAP tests). Merge, staging applies it automatically, the owner runs `db-production.yml`.
2. **App change** that uses it: separate PR. Merge, Cloudflare deploys.
3. **Cleanup** of old columns or code: later PR.
4. App-only changes: PR, check the preview URL, merge.
5. **Rollback:** app = redeploy the previous Cloudflare deployment (owner). Database = forward-fix migration, no down migrations. Before any production DB push the owner takes a backup (T-8.06).

---

## 4. Repository blueprint

```
lolys-store/
|-- roadmap.md                   this file
|-- SECURITY.md  README.md  package.json  index.html  vite.config.ts  tsconfig*.json
|-- .nvmrc  .editorconfig  .gitignore  .env.example  .semgrep/
|-- .github/
|   |-- CODEOWNERS  dependabot.yml  pull_request_template.md
|   '-- workflows/               ci.yml  db-staging.yml  db-production.yml
|                                forecast.yml  zap.yml  keepalive.yml
|-- docs/
|   |-- spec/                    security-model  error-codes  database-contract
|   |                            design-system  analytics-plan
|   |-- adr/                     0000-template.md  0001-stack.md ...
|   |-- runbooks/                local-dev  first-admin  delivery-fees  deploy-db  auth-email
|   |                            auth-hardening  admin-onboarding  incident-response  backup-restore
|   |                            monitoring  data-requests  dependencies  analytics  weekly
|   |-- analytics/               model-card.md
|   |-- design/                  shop-style-reference.md  demo/  brand/
|   |-- db/initial-sql/          01_schema.sql ... 06_storage.sql (read-only originals)
|   |-- Accessories_Store_Project_Plan.docx
|   |-- security-review.md  launch-checklist.md  perf-report.md
|-- analytics/                   Python project (see docs/spec/analytics-plan.md)
|-- e2e/                         Playwright specs, security suite, global setup
|-- perf/                        k6 load scripts (staging only)
|-- public/                      brand/ placeholders/ fonts/ _headers robots.txt .well-known/security.txt
|-- scripts/                     roadmap.mjs  check-secrets  check-bundle  check-migrations
|                                check-i18n  check-sql
|-- supabase/
|   |-- config.toml  seed.sql
|   |-- migrations/              timestamped, append-only
|   '-- tests/                   database/*.test.sql  concurrency.sh
'-- src/
    |-- main.tsx  App.tsx  routes.tsx
    |-- lib/                     env  supabase  format  errors  step-up  cart storage
    |-- i18n/                    ar.json  index.ts
    |-- types/                   database.types.ts (generated)  index.ts
    |-- styles/                  tokens.css  index.css
    |-- components/ui/           Button  Pill  Card  Input  Dialog  Toast  Skeleton  ornaments/
    |-- components/layout/       Navbar  Footer  Layout
    '-- features/
        |-- auth/  catalog/  cart/  checkout/  orders/  account/  payments/
        '-- admin/               products  categories  orders  payments  customers  delivery
                                 settings  audit  dashboard  forecast  analytics
```

---

## 5. Roadmap

Task format and the tool that reads it are defined in Appendix A. Status values: `todo`, `doing`, `done`, `blocked`, `skip`.

| Phase | Goal | Exit criteria |
|---|---|---|
| 0 Foundations | Repo, tooling, CI, brand design system, security basics | PR gets green CI and a preview URL; kit page renders in both themes; secret scanning on |
| 1 Database | Verified schema as migrations, security hardening, payments, tests, deploy workflows | `supabase test db` green in CI; admin needs `aal2`; staging receives migrations |
| 2 App shell | Routing, Arabic layout, auth, MFA, error framework | A user can register, log in and see their role; an admin is forced through MFA |
| 3 Storefront | Home, category, product, cart, search | A guest can browse and fill a cart on a phone, in Arabic |
| 4 Checkout and orders | Location form, COD and InstaPay QR, my orders, account | Both payment paths work end to end; stock decreases; e2e green |
| 5 Admin | Full control of catalogue, orders, payments, settings, audit, exports | The admin runs the shop without SQL |
| 6 Dashboard | Revenue and operations dashboard | KPIs, charts, low stock visible |
| 7 Quality and security hardening | Arabic review, accessibility, performance, security tests and scans, legal | Budgets met; axe clean; security review and scans done |
| 8 Launch | Production setup, monitoring, runbooks, soft launch | Real test orders succeed on phones; admins enrolled on two devices |
| 9 AI analytics | Forecasting and analysis | Weekly forecast job runs; the admin sees forecasts, reorder advice and analyses |

### Phase 0: Foundations

#### T-0.01: Bootstrap the repository
`status: done` `owner: engineering` `needs: none` `size: S`
- **Do:** Create the Vite + React + TypeScript (strict) project with npm. Add the folder skeleton from section 4, `.nvmrc` (current Node LTS), `.editorconfig`, `.gitignore` (ignore `.env*` except `.env.example`, `dist`, `coverage`, `playwright-report`, `supabase/.temp`), `.env.example` (names only) and a README with run instructions.
- **Done when:** `npm ci && npm run dev` serves a blank page; `npm run build` passes; the repo contains no secrets.
- **Verify:** `npm ci && npm run build`

#### T-0.02: Quality tooling
`status: done` `owner: engineering` `needs: T-0.01` `size: M`
- **Do:** Add ESLint (flat config: typescript-eslint, react-hooks, jsx-a11y), Prettier, Vitest + Testing Library + jsdom, the `@/` path alias, and the npm scripts from Appendix F (stub those that depend on later tasks). Add one sample test.
- **Done when:** `lint`, `format:check`, `typecheck`, `test:unit` and `verify` all pass on the skeleton.
- **Verify:** `npm run verify`

#### T-0.03: Roadmap tool
`status: done` `owner: engineering` `needs: T-0.01` `size: M`
- **Do:** Write `scripts/roadmap.mjs` (Node only, no dependencies) implementing Appendix A: `status`, `next`, `check`, `set <id> <status>`. Add npm scripts `roadmap`, `roadmap:next`, `roadmap:check`. Add parser tests with small fixtures.
- **Done when:** `roadmap:check` passes on this file and fails on fixtures with a duplicate ID, an unknown dependency, a cycle and a bad status; `roadmap:next` prints the first `todo` engineering task whose needs are all `done` or `skip`.
- **Verify:** `npm run roadmap:check && npm run roadmap:next`

#### T-0.04: Development instructions (retired)
`status: done` `owner: engineering` `needs: T-0.03` `size: S`
- **Do:** Record the original development rules and commands. The standalone instruction files were retired during repository cleanup.
- **Done when:** Contributors can find the commands and project rules in the maintained documentation.
- **Verify:** See [engineering commands](scripts/README.md) and section 1 of this roadmap.

#### T-0.05: PR, ADR and runbook templates
`status: done` `owner: engineering` `needs: T-0.01` `size: S`
- **Do:** Add `.github/pull_request_template.md` (Appendix C), `docs/adr/0000-template.md` (Appendix D), `docs/adr/0001-stack.md` recording section 3.1 with the exact installed versions, and `docs/runbooks/README.md` listing the planned runbooks.
- **Done when:** the files exist and ADR-0001 lists real versions from `package.json`.
- **Verify:** manual review

#### T-0.06: CI v1
`status: done` `owner: engineering` `needs: T-0.02, T-0.03` `size: M`
- **Do:** Add `.github/workflows/ci.yml` with jobs `static`, `unit`, `build`, `roadmap` per section 3.3. Use `permissions: contents: read`, a concurrency group per ref (cancel in-progress on PRs), npm cache, Node version from `.nvmrc`, actions pinned to full SHAs.
- **Done when:** a test PR shows all four jobs green, and a deliberately broken lint rule turns `static` red (then revert).
- **Verify:** open the PR and read the checks

#### T-0.07: Brand tokens and self-hosted fonts
`status: done` `owner: engineering` `needs: T-0.02` `size: M`
- **Do:** Implement `docs/spec/design-system.md` in `src/styles/tokens.css` (Tailwind v4 `@theme`): the Lolys' light theme (cream, blush pink, cocoa brown, gold) and the "cocoa night" dark theme keyed on `[data-theme=dark]`. Self-host the fonts (woff2, no third-party font requests) with their licenses. Set `<html lang="ar" dir="rtl">`. Theme behavior is split into T-0.07b to keep each review near 400 authored lines; the original requirements are preserved across both tasks.
- **Done when:** a unit test recomputes every published contrast pair from the tokens and meets the ratios in the spec; typography, shape and focus tokens match the spec; no external font or script requests.
- **Verify:** `npm run test:unit`

#### T-0.07b: Persistent and accessible theme switching
`status: done` `owner: engineering` `needs: T-0.07` `size: M`
- **Do:** Complete the behavior split from T-0.07: add `ThemeProvider`, `useTheme` and an accessible Arabic theme toggle. Use localStorage key `theme`, default to `prefers-color-scheme`, and initialize the theme inline before first paint. Preserve operation if browser storage is unavailable and keep the selected theme consistent with system changes.
- **Done when:** the toggle works with pointer and keyboard, persists, restores without a wrong-theme flash, and respects the documented 44px target/focus/contrast requirements; both themes pass at 360px and 1280px in RTL and LTR. Tests cover stored, system and unavailable-storage cases.
- **Verify:** `npm run test:unit`

#### T-0.08: UI actions and cards
`status: done` `owner: engineering` `needs: T-0.07b` `size: M`
- **Do:** Build RTL-first Button (cocoa primary pill, blush secondary pill, ghost, danger), IconButton and Card (28px radius, soft shadow, 20px inner image radius and 8px frame) per `docs/spec/design-system.md`. Start the dev-only `/__kit` route with both themes and LTR/RTL samples, excluded from production builds. Split the original UI kit across T-0.08b through T-0.08e under the 400-line review rule; retain every original requirement.
- **Done when:** buttons support keyboard activation and native disabled/form behavior; icon actions have accessible names and mirror only directional artwork; 44px targets and focus outlines are retained; every component has a test; cards respect reduced motion; no hard-coded colors, radii or shadows outside tokens. Both themes checked at 360/1280 in RTL/LTR.
- **Verify:** `npm run verify`

#### T-0.08b: UI text and search fields
`status: done` `owner: engineering` `needs: T-0.08` `size: M`
- **Do:** Continue the UI kit per `docs/spec/design-system.md`: Input and SearchInput (pill with round submit), Select and Textarea. Extend `/__kit` with labelled Arabic examples, error/disabled states and both directions/themes. Checkbox/Radio are split into T-0.08f under the review-size rule; no requirements removed.
- **Done when:** every component has behavior tests; labels never rely on placeholders; errors are accessible; controls have 44px targets and visible focus; tokens/logical styling and reduced motion are preserved.
- **Verify:** `npm run verify`

#### T-0.08f: UI choice controls
`status: done` `owner: engineering` `needs: T-0.08b` `size: S`
- **Do:** Complete the form-control inventory split from T-0.08b: labelled Checkbox and Radio, Arabic examples in `/__kit`, disabled and checked states, unique radio groups in repeated previews. Follow `docs/spec/design-system.md`.
- **Done when:** label activation, Space/arrow navigation, disabled behavior and group isolation have tests; selection includes a non-color mark; controls have 44px targets and visible focus in both directions/themes, with documented tokens only.
- **Verify:** `npm run verify`

#### T-0.08c: UI feedback and navigation
`status: done` `owner: engineering` `needs: T-0.08f` `size: M`
- **Do:** Continue the UI kit: Toast and Tabs per `docs/spec/design-system.md`. Extend `/__kit` with Arabic examples in both themes and directions. Dialog is split into T-0.08g to keep reviews small.
- **Done when:** every component has behavior tests; tabs have unique relationships and keyboard navigation in both directions; feedback is accessible; controls have 44px targets and focus outlines; tokens and reduced motion are preserved.
- **Verify:** `npm run verify`

#### T-0.08g: Accessible dialogs
`status: done` `owner: engineering` `needs: T-0.08c` `size: M`
- **Do:** Complete the dialog split from T-0.08c per `docs/spec/design-system.md`; add an Arabic `/__kit` example in both themes and directions.
- **Done when:** dialog naming, focus containment/restoration, controlled open/close and Escape work; behavior tests pass; controls have 44px targets and focus outlines; tokens and reduced motion are preserved.
- **Verify:** `npm run verify`

#### T-0.08d: UI labels and brand ornaments
`status: done` `owner: engineering` `needs: T-0.08g` `size: M`
- **Do:** Finish the component inventory with Pill/Chip, Badge, Skeleton and SVG ornaments using `currentColor`: ribbon bow, ribbon divider, sparkle, pearl loader and arch frame. Follow `docs/spec/design-system.md` and add every example to `/__kit`.
- **Done when:** each component has a test; states include text or icons, not color alone; ornaments follow themes; animations stop under reduced motion; arch/card/image shapes use the documented tokens.
- **Verify:** `npm run verify`

#### T-0.08e: UI kit token guard and final verification
`status: done` `owner: engineering` `needs: T-0.08d` `size: M`
- **Do:** Complete the original UI-kit acceptance gate: add a grep-based token check to `verify`, test rejection of hard-coded colors/radii/shadows, and verify `/__kit` contains the full inventory in both themes and an LTR sample while remaining excluded from production builds.
- **Done when:** token guard fails on negative fixtures and passes the repo; all components have tests; the full kit passes keyboard, 44px target, focus, direction icon and reduced-motion checks at 360/1280 in RTL/LTR and both themes; production artifacts exclude kit code/assets/copy.
- **Verify:** `npm run verify`

#### T-0.08h: Bilingual interface and production dictionaries
`status: done` `owner: engineering` `needs: T-0.08d` `size: M`
- **Do:** Review the owner-requested Arabic/English implementation recorded in OD-003; document ADR-0002, use the existing accessible Button for the language switch, and keep preview copy out of production. Language changes must not alter catalogue error/authentication rules. Persistence and detailed verification are split into T-0.08i under the review-size rule.
- **Done when:** shipped controls and previews switch language/direction; labels identify the destination language; tokens/focus/44px requirements hold; production excludes preview code/copy/assets; both themes/directions pass at 360/1280. Incoming source and history preserved.
- **Verify:** `npm run verify`

#### T-0.08i: Language preference behavior and verification
`status: done` `owner: engineering` `needs: T-0.08h` `size: S`
- **Do:** Complete ADR-0002 behavior checks for device selection, valid/invalid saved choices, blocked storage, keyboard switching, translated labels and document direction before paint. Verify dictionary key parity and unchanged Arabic catalogue-error previews. Retain the existing theme preference independently.
- **Done when:** behavior tests and full verification pass; UI language/direction and focus match both themes at 360/1280, including reduced motion; production preview exclusion still passes.
- **Verify:** `npm run verify`

#### T-0.08j: Compact authentication form preview
`status: done` `owner: engineering` `needs: T-0.08i` `size: S`
- **Do:** Polish the development UI-kit login/register preview with centered panels capped at the documented readable form width. Keep fields full width inside their panel, stack them on narrow screens, and place the two panels side by side only when the viewport allows. Use existing tokens, labels, focus behavior and both language directions.
- **Done when:** login and registration previews no longer stretch across the page; fields remain readable and full width within each panel; mobile layout remains usable; tests and production preview exclusion pass.
- **Verify:** `npm run verify`

#### T-0.09: Repo guards
`status: done` `owner: engineering` `needs: T-0.06` `size: M`
- **Do:** Write `scripts/check-secrets.mjs`: scan tracked files and `dist/`; fail on any JWT whose decoded payload has `role: service_role`, on `sb_secret_` keys, and on `service_role` strings outside an allowlist of docs and tests (the public anon key may appear in `dist/`). Write `scripts/check-bundle.mjs`: gzip budget for initial route JS of 200 KB or less, admin chunk separate. Wire both into the `build` job.
- **Done when:** a planted fake secret makes the script fail; a budget breach is shown once, then reverted.
- **Verify:** `npm run check:secrets && npm run build && npm run check:bundle`

#### T-0.10: Protect main
`status: done` `owner: human` `needs: T-0.06` `size: S`
- **Do:** In GitHub settings require PRs and passing checks (`static`, `unit`, `build`, `roadmap`; add `secrets`, `db`, `e2e`, `sast` and `analytics` when they exist), squash merge only, no force-push, delete merged branches.
- **Done when:** a direct push to `main` is rejected.
- **Verify:** attempt a push to `main`

#### T-0.11: Cloudflare Pages project
`status: done` `owner: human` `needs: T-0.06` `size: S`
- **Do:** Create the Pages project from the GitHub repo (Git integration): framework preset Vite, build command `npm run build`, output directory `dist`, production branch `main`, preview deployments on. Environment variables are added in T-1.11 and T-1.13.
- **Done when:** a PR gets a preview URL and `main` deploys.
- **Verify:** open the preview URL

#### T-0.12: Security basics in the repository
`status: done` `owner: engineering` `needs: T-0.06` `size: M`
- **Do:** Add `SECURITY.md` (how to report a vulnerability privately), `public/.well-known/security.txt`, `.github/CODEOWNERS` assigning the owner (H-09) to `supabase/migrations/**`, `src/features/auth/**`, `src/features/admin/**`, `.github/workflows/**`, `public/_headers` and `docs/spec/security-model.md`, `.github/dependabot.yml` (npm, github-actions and pip for `analytics/`, weekly), a `secrets` CI job running gitleaks, and add `CLAUDE-SECURITY-*/` to `.gitignore`.
- **Done when:** the files exist; the `secrets` job fails on a planted fake key and passes without it; the Dependabot config validates.
- **Verify:** open a PR and read the checks

#### T-0.13: GitHub security settings
`status: done` `owner: human` `needs: T-0.12` `size: S`
- **Do:** Turn on secret scanning with push protection, Dependabot alerts and security updates, and private vulnerability reporting. Require CODEOWNERS review for the protected paths. Require two-factor authentication on every GitHub account with access.
- **Done when:** a push containing a test secret is blocked, and a PR touching a protected path requests the owner's review.
- **Verify:** try both once on a scratch branch

#### T-0.09b: Initial-route bundle guard
`status: done` `owner: engineering` `needs: T-0.09` `size: M`
- **Do:** Complete the repository-guard split: write `scripts/check-bundle.mjs` to enforce a gzip budget for initial-route JS of 200 KB or less, with the admin chunk separate. Wire it into the `build` CI job and preserve the secret guard.
- **Done when:** a budget breach is shown once then reverted; initial dependencies are counted, lazy admin code is excluded from the initial route, and full verification passes.
- **Verify:** `npm run build && npm run check:bundle && npm run verify`

### Phase 1: Database and backend contract

#### T-1.01: Local Supabase project
`status: done` `owner: engineering` `needs: T-0.01` `size: S`
- **Do:** Run `supabase init`. In `supabase/config.toml` set the auth site URL to `http://localhost:5173` and turn email confirmations off locally. Add scripts `db:start`, `db:stop`, `db:reset`, `db:test`, `db:types`. Document the Docker requirement in the README.
- **Done when:** `npm run db:start` brings the stack up and `supabase status` prints the API URL and keys.
- **Verify:** `npm run db:start && supabase status`

#### T-1.02: Convert the tested SQL into migrations
`status: done` `owner: engineering` `needs: T-1.01` `size: L`
- **Do:** From `docs/db/initial-sql/`: files 01 to 04 become separate timestamped migrations (schema, security, functions, views); the governorates insert (05 part A) becomes a reference-data migration; 06 becomes a storage migration; the demo catalogue (05 part B) goes to `supabase/seed.sql`; the first-admin snippet goes to the runbook (T-1.14), not the seed. Leave the originals untouched. The SQL was tested on PostgreSQL 16 with stand-ins for Supabase auth and storage, not on the real stack: fix whatever the real stack rejects inside these not-yet-merged migrations and note each fix in the Work log.
- **Done when:** `supabase db reset` succeeds from scratch; `governorates` has 27 rows; the seed gives 4 categories and 6 products; RLS is enabled on all 8 public tables; `delivery_fees` is empty.
- **Verify:** `npm run db:reset` then `psql "postgresql://postgres:postgres@127.0.0.1:54322/postgres" -c "select count(*) from public.governorates"` (use the URL from `supabase status`)

#### T-1.03: Generated database types
`status: done` `owner: engineering` `needs: T-1.02` `size: S`
- **Do:** `npm run db:types` writes `src/types/database.types.ts` (`supabase gen types typescript --local`). Add `src/types/index.ts` re-exporting helpers (`Tables`, `TablesInsert`, `Enums`).
- **Done when:** the generated file is committed and `typecheck` passes.
- **Verify:** `npm run db:types && git diff --exit-code && npm run typecheck`

#### T-1.04: pgTAP harness
`status: done` `owner: engineering` `needs: T-1.02` `size: M`
- **Do:** Create `supabase/tests/database/`. Vendor the Supabase test helpers (basejump `supabase-test-helpers`: `tests.create_supabase_user`, `tests.authenticate_as`, `tests.clear_authentication`, `tests.rls_enabled`) as `00000-supabase_test_helpers.sql`. Add `01_rls_enabled.test.sql` asserting RLS is on for every `public` table (scenario S17).
- **Done when:** `supabase test db` passes, and temporarily disabling RLS on one table makes it fail (then revert).
- **Verify:** `npm run db:test`

#### T-1.05: DB tests: auth and visibility
`status: done` `owner: engineering` `needs: T-1.04` `size: M`
- **Do:** Implement scenarios S1, S2, S3, S8, S9, S15 (`docs/spec/database-contract.md` (section 10)) in `02_auth_visibility.test.sql`.
- **Done when:** all assertions pass, and each scenario fails if its protecting policy or grant is removed (spot-check two).
- **Verify:** `npm run db:test`

#### T-1.06: DB tests: orders and cancellation
`status: done` `owner: engineering` `needs: T-1.04` `size: L`
- **Do:** Implement scenarios S4, S5, S6, S10, S11 in `03_orders.test.sql` and `04_cancel_restock.test.sql`.
- **Done when:** all assertions pass; failed orders leave no rows and no stock change.
- **Verify:** `npm run db:test`

#### T-1.07: DB tests: admin and privileges
`status: done` `owner: engineering` `needs: T-1.04` `size: M`
- **Do:** Implement scenarios S12, S13, S14, S16 in `05_admin.test.sql` and `06_privileges.test.sql`.
- **Done when:** all assertions pass.
- **Verify:** `npm run db:test`

#### T-1.08: Concurrency check
`status: done` `owner: engineering` `needs: T-1.06` `size: M`
- **Do:** Write `supabase/tests/concurrency.sh`: two `psql` sessions against the local database (URL from `supabase status`); session A places an order for the last units and holds the transaction for a few seconds; session B orders the same product. Add script `db:test:concurrency`. This is scenario S7.
- **Done when:** B waits, then fails with the out-of-stock error; final `stock_quantity` and `sold_count` are correct; the script exits non-zero if overselling happens.
- **Verify:** `npm run db:test:concurrency`

#### T-1.09: CI db job and migration guard
`status: done` `owner: engineering` `needs: T-1.05, T-1.06, T-1.07, T-1.08, T-0.06` `size: M`
- **Do:** Add job `db` (3.3): `supabase/setup-cli@v1`, `supabase start`, `supabase db reset`, `supabase test db`, the concurrency script, regenerate types and fail on diff. Add `scripts/check-migrations.mjs`: fail if a migration that exists on `origin/main` is modified, deleted or renamed in the PR.
- **Done when:** a PR that edits a merged migration fails, and a PR with out-of-date types fails.
- **Verify:** open a PR and read the checks. Then ask the owner to add `db` to the required checks (T-0.10).

#### T-1.10: Stable error codes
`status: done` `owner: engineering` `needs: T-1.09` `size: M`
- **Do:** One new migration (never edit merged ones) that recreates `place_order`, `cancel_my_order`, `admin_dashboard` and `orders_status_guard` so every `raise exception` also sets `using hint = '<code>'` from `docs/spec/error-codes.md` (stock errors add `detail = 'left=<n>'`). English messages stay for logs and tests. Add pgTAP checks (scenario S18) and regenerate types. (`admin_set_role` is dropped in T-1.15, so it is left alone here.)
- **Done when:** every failure path returns its code in `hint`, and all earlier tests still pass.
- **Verify:** `npm run db:reset && npm run db:test`

#### T-1.11: Staging Supabase project
`status: done` `owner: human` `needs: T-0.11` `size: S`
- **Do:** Create the second free Supabase project (`shop-staging`) and note its project ref. Add GitHub secrets `SUPABASE_ACCESS_TOKEN`, `STAGING_PROJECT_REF`, `STAGING_DB_PASSWORD`. Set the Cloudflare **Preview** environment variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to the staging values.
- **Done when:** the secrets and variables exist (names are listed in `docs/runbooks/deploy-db.md`, never the values).
- **Verify:** `db-staging.yml` runs green (after T-1.12)

#### T-1.12: DB deploy workflows
`status: done` `owner: engineering` `needs: T-1.09` `size: M`
- **Do:** Add `.github/workflows/db-staging.yml` (on push to `main` touching `supabase/migrations/**`: setup CLI, `supabase link --project-ref`, `supabase db push`) and `.github/workflows/db-production.yml` (`workflow_dispatch` only; requires the input `PRODUCTION`; same steps with the production secrets). Never echo secrets. Document both in `docs/runbooks/deploy-db.md`, including: a paused free project must be restored in the dashboard before the job can connect.
- **Done when:** both files pass `actionlint` (if available) and review; the staging run succeeds once T-1.11 is done.
- **Verify:** review the workflow files

#### T-1.13: Production Supabase project
`status: done` `owner: human` `needs: T-1.11` `size: S`
- **Do:** Create the first Supabase project for production. Add GitHub secrets `PRODUCTION_PROJECT_REF`, `PRODUCTION_DB_PASSWORD`. Set the Cloudflare **Production** environment variables. Push nothing yet.
- **Done when:** secrets and variables exist.
- **Verify:** checklist in `docs/runbooks/deploy-db.md`

#### T-1.14: Database runbooks
`status: done` `owner: engineering` `needs: T-1.02` `size: S`
- **Do:** Write `docs/runbooks/local-dev.md` (Docker, start and stop, test users, where local emails appear: see `supabase status`), `first-admin.md` (sign up, then the owner-run SQL update from `05_seed.sql`) and `delivery-fees.md` (insert examples; no row means not available).
- **Done when:** a new developer can follow them from a clean machine.
- **Verify:** manual review

#### T-1.15: Admin hardening (two factors in the database)
`status: done` `owner: engineering` `needs: T-1.10` `size: M`
- **Do:** One new migration (S19, S20, S30). `is_admin()` returns true only when the role is `admin` and `auth.jwt() ->> 'aal'` is `aal2`. Add `require_admin()` (raises ADM-002 for an admin at `aal1`, otherwise ADM-001) and call it first in every admin function. Drop `admin_set_role`. Add a trigger that blocks changes to `profiles.role` unless the session user is the database owner. Clamp sign-up metadata in `handle_new_user` (name 100, phone 20 characters). Add length checks to text columns. Make sure every admin policy goes through `is_admin()`.
- **Done when:** pgTAP shows an admin at `aal1` reads zero admin rows and gets ADM-002, and at `aal2` it works; API attempts to change a role fail; `admin_set_role` no longer exists; owner SQL can still promote an account.
- **Verify:** `npm run db:reset && npm run db:test`

#### T-1.16: Audit log
`status: done` `owner: engineering` `needs: T-1.15` `size: M`
- **Do:** Migration (S21). Table `audit_log` as in `docs/spec/database-contract.md`: readable only by an admin at `aal2`, no write grants for any API role, and a trigger that blocks update and delete. Triggers on products (name, price, discount, stock, active, featured), categories, delivery_fees, shop_settings, orders (status, payment fields, tracking) and profiles (role) record actor, role and old and new values when the actor is an admin or the database owner. An `audit_event()` helper for functions.
- **Done when:** admin changes appear with actor and values; stock changes made by `place_order` do not; update and delete of log rows fail even for the owner role.
- **Verify:** `npm run db:test`

#### T-1.17: Shop settings
`status: done` `owner: engineering` `needs: T-1.16` `size: M`
- **Do:** Migration (S22). `shop_settings` and `admin_update_setting(p_key, p_value)` with the allow-list and typed validation from the contract. Anonymous users read public keys only. Direct writes are revoked. Changes are audited. Seed defaults. Set size and type limits on the `product-images` bucket (3 MB; JPEG, PNG, WebP).
- **Done when:** unknown keys and invalid values return ADM-008 and ADM-007; private keys are invisible to anonymous users and customers.
- **Verify:** `npm run db:test`

#### T-1.18: Orders v2 and payments
`status: done` `owner: engineering` `needs: T-1.17` `size: L`
- **Do:** Migration (S23, S24, S25). Add `instapay_qr` to `payment_method`; add enum `payment_status`; add the new order columns and the structured address fields; add the profile address columns; replace `place_order` with the v2 signature (`p_items`, `p_delivery_method`, `p_payment_method`, `p_ship`), enforcing settings (enabled methods, payment window), field lengths and error codes; add `submit_payment_proof`, `admin_review_payment` and `expire_unpaid_orders` (schedule with `pg_cron` every 30 minutes if available, otherwise document a manual admin button); add a trigger that sets COD orders to `paid` on delivery; create the private bucket `payment-proofs` with per-user folder policies and admin read and delete; make `payment_reference` unique.
- **Done when:** S23 to S25 pass; a proof path outside `<uid>/<order_id>/` is refused; overdue unpaid InstaPay orders are cancelled and restocked.
- **Verify:** `npm run db:reset && npm run db:test`

#### T-1.19: Catalog admin support
`status: done` `owner: engineering` `needs: T-1.18` `size: M`
- **Do:** Migration (S26). Add `categories.is_active`, `categories.show_on_home` and `products.is_featured`. Image columns hold storage paths and are pattern-checked (`docs/spec/database-contract.md`). Add `admin_delete_product` (only if never ordered) and `admin_delete_category(p_id, p_move_to)`. Storefront policies show only active categories and products.
- **Done when:** deleting an ordered product returns ADM-004; deleting a non-empty category without a target returns ADM-005; URLs and bad paths in image columns are refused.
- **Verify:** `npm run db:test`

#### T-1.20: Abuse controls
`status: done` `owner: engineering` `needs: T-1.18` `size: M`
- **Do:** Migration (S27, S28). Add `rate_limits` and `check_rate_limit()` and use it in `place_order`, `submit_payment_proof` and `cancel_my_order`. In `place_order` also cap order lines (30), quantity per line (20 or the stock) and pending orders per customer (setting `pending_order_limit`, default 3). Rate-limit by user id; add IP-based limits only after confirming on staging which forwarded-address value can be trusted.
- **Done when:** the fourth pending order returns ORD-010; repeated calls return SYS-003 and recover after the window.
- **Verify:** `npm run db:test`

#### T-1.21: Stock ledger
`status: done` `owner: engineering` `needs: T-1.18` `size: M`
- **Do:** Migration (S29). Table `stock_movements` filled by a trigger on `products.stock_quantity`. Functions set the reason with `set_config('app.stock_reason', ...)`; an unexplained admin edit is recorded as `admin_adjust`.
- **Done when:** every order, cancellation and admin edit appears with delta, reason and actor; the movements add up to the current stock for the seed data.
- **Verify:** `npm run db:test`

#### T-1.22: SQL guard script
`status: done` `owner: engineering` `needs: T-1.09` `size: M`
- **Do:** Write `scripts/check-sql.mjs` (script `check:sql`). It fails if a migration uses `execute` with string concatenation (`||`) instead of `format('%I')`, `%L` or `USING`; if a `security definer` function has no `set search_path`; if a `create table` in `public` has no RLS enabled in the same or a later migration; or if a table outside the allow-list is granted to `anon`. Run it in the `db` job.
- **Done when:** a fixture for each violation fails, and the real migrations pass.
- **Verify:** `npm run check:sql`

#### T-1.23: Order approval and saved address migration
`status: done` `owner: engineering` `needs: T-1.18, T-1.22` `size: M`
- **Do:** Migration (S32 to S37). Add `awaiting_approval` to enum `payment_status`. Settings allow-list: `require_order_approval` (boolean, default true, public), `approval_window_hours` (integer 1 to 72, default 24, private). Set `instapay_qr_path` and `instapay_handle` to private. Update `place_order` to set `awaiting_approval` and no deadline when approval required; save address to profile if missing or if `save_address` is ticked. Add `admin_approve_order(p_order_id, p_note default null)` (sets confirmed, awaiting_proof, payment_deadline). Add `admin_reject_order(p_order_id, p_reason)` (cancels and restocks). Add `get_payment_instructions(p_order_id)` returning QR path, handle, amount, deadline only for order owner while awaiting_proof/under_review/rejected, raising PAY-007 before approval. Refuse `submit_payment_proof` before approval (PAY-007). In `orders_status_guard`, refuse shipped/delivered for unpaid InstaPay orders (ORD-015). `expire_unpaid_orders()` also cancels unapproved orders past `approval_window_hours`.
- **Done when:** S32 to S37 pass in pgTAP; check:sql and check:migrations pass.
- **Verify:** `npm run db:reset && npm run check:sql`

#### T-1.09b: Append-only migration guard
`status: done` `owner: engineering` `needs: T-0.06` `size: M`
- **Do:** Implement `check:migrations` to reject modification, deletion or renaming of migrations already on `origin/main`; wire into local verification and the existing static CI job. Use the pre-push SHA on main so the post-push check cannot compare a rewrite against itself. No database or cloud connections.
- **Done when:** real Git fixtures prove committed/staged/unstaged edits, deletion, rename and missing-history rejection; additions pass; CI runs the guard and negative fixtures. Owner workflow review remains required. T-1.09 retains database/type and actual merged-migration PR acceptance.
- **Verify:** `node --test scripts/check-migrations.test.mjs && npm run check:migrations && npm run verify`; read PR checks.

### Phase 2: App shell

#### T-2.01: Environment and Supabase client
`status: done` `owner: engineering` `needs: T-1.03` `size: S`
- **Do:** Add `src/lib/env.ts` (Zod-validated `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_TURNSTILE_SITE_KEY`, readable failure message) and `src/lib/supabase.ts` (typed `createClient<Database>`).
- **Done when:** booting without env values shows a clear error screen in development; a unit test covers validation.
- **Verify:** `npm run test:unit`

#### T-2.02: Routing and layout
`status: done` `owner: engineering` `needs: T-0.08e, T-2.01` `size: L`
- **Do:** React Router with lazy routes. `Layout` with Navbar (Lolys' logo, search pill, links المتجر / تصفّح / عن المتجر, cart pill with count, account menu, theme and language toggles) and Footer (cocoa band with policy links). 404 page, scroll restoration, skip link, mobile navigation. Routes: `/`, `/category/:slug`, `/product/:id`, `/cart`, `/login`, `/checkout`, `/pay/:orderId`, `/account/orders`, `/account/security`, `/admin/*`, and the policy pages.
- **Done when:** every route renders a placeholder, is keyboard navigable, fits a 360px viewport, and looks right in RTL in both themes.
- **Verify:** `npm run verify` and manual check

#### T-2.03: Arabic i18n scaffold
`status: done` `owner: engineering` `needs: T-2.02, T-0.08i` `size: M`
- **Do:** Set up i18next with `src/i18n/ar.json` and `en.json` as shipped languages (ADR-0002) (the copy deck in `docs/spec/design-system.md` is the starting content), language-dependent `lang`/`dir` on `<html>`, `t()` for every string, Arabic plural rules, Western digits. Add `src/lib/format.ts` (`formatEGP` with `Intl.NumberFormat('ar-EG-u-nu-latn', { style: 'currency', currency: 'EGP' })`, dates with `Intl.DateTimeFormat('ar-EG-u-nu-latn')`). Phone numbers, emails and order numbers render inside `dir="ltr"` spans. Add `scripts/check-i18n.mjs` (no key used in code is missing from either locale, no unused production keys; kit keys are development-only) and the `check:i18n` script.
- **Done when:** the whole shell renders in Arabic RTL and English LTR; the check runs in the `static` job; unit tests cover `formatEGP`.
- **Verify:** `npm run check:i18n && npm run test:unit`

#### T-2.04: Authentication (generic and bot-resistant)
`status: done` `owner: engineering` `needs: T-2.01, T-2.02` `size: L`
- **Do:** `AuthProvider` (session, profile, role, `aal`), `useAuth`; Login, Register and Reset pages in Arabic. Rules: (1) every login failure shows the same message, AUTH-001, never which field was wrong; (2) sign-up, password reset and resend show the same neutral message, AUTH-010, whether or not the email exists; (3) Cloudflare Turnstile on sign-in, sign-up and reset (`captchaToken`), failures map to AUTH-003; (4) the same network calls happen for known and unknown emails; (5) password rules are shown up front (10 characters or more); (6) a neutral "resend the confirmation email" link is always visible; (7) no auth error text is rendered raw. Logout, `RequireAuth` and `RequireAdmin` (UI-only guards; T-2.06 adds MFA).
- **Done when:** unit tests prove the same message and the same number of requests for "wrong password" and "unknown email"; the reset message is identical for known and unknown emails; sign-up with an existing email shows AUTH-010.
- **Verify:** `npm run test:unit` and manual check against `db:start`

#### T-2.04b: Complete password recovery after the email link
`status: done` `owner: engineering` `needs: T-2.04` `size: M`
- **Do:** Fix the owner-reported reset loop by waiting for Supabase session initialization, then showing a new-password/confirmation form on the existing reset route. Retain expired-link handling, neutral request responses, server authorization, strength validation and MFA controls (SEC-01/05/06).
- **Done when:** Valid recovery session can set a new password; invalid/reused links do not restart a silent loop; anonymous requests remain neutral; both languages and full verification pass. Record owner-confirmed verification-email delivery separately from recovery acceptance.
- **Verify:** Unit tests, real local recovery-link browser test and npm run verify.

#### T-2.05: Data and feedback plumbing
`status: done` `owner: engineering` `needs: T-2.02` `size: M`
- **Do:** `QueryClientProvider` defaults (retry policy, stale times), a global error boundary, toast hooks, and shared `ErrorPanel` and `EmptyState` components alongside the existing `Skeleton`.
- **Done when:** a failing query shows the error panel with a retry button; tests cover it.
- **Verify:** `npm run test:unit`

#### T-2.06: Two-factor login (TOTP)
`status: done` `owner: engineering` `needs: T-2.04` `size: L`
- **Do:** TOTP with Supabase Auth MFA: enroll (QR code and manual key), verify, challenge at login for any enrolled user, list and remove factors (removal needs a fresh `aal2`), `useAal()` from `getAuthenticatorAssuranceLevel`. Admins must enroll before any admin screen loads: `RequireAdmin` sends them to enrollment, then to the challenge until the session is `aal2`. Customers are offered 2FA from the account page (O-13). Encourage a second device. Arabic copy; AUTH-005 and AUTH-006 errors.
- **Done when:** an admin with only a password reaches the enrollment screen and nothing else; after verification the session is `aal2` and admin screens load; wrong or expired codes show AUTH-006; tests cover the gate logic.
- **Verify:** `npm run test:unit` and manual check

#### T-2.06c: Repair hosted profile loading and admin-role resolution
`status: doing` `owner: engineering` `needs: T-2.04, T-2.06` `size: S`
- **Do:** Diagnose the owner's Cloudflare/Supabase role mismatch; preserve database-authoritative role and address loading when the optional avatar column is absent; expose other profile failures with localized retry; prevent stale session responses restoring privileges. Follow `docs/spec/security-model.md` and `docs/runbooks/hosted-repair-2026-10-26.md`.
- **Done when:** Profile, retry, promotion, sign-out race and unchanged MFA gates have regression evidence; full verify and relevant browser gates pass; owner review and hosted schema/account acceptance are recorded. No production account or schema changes are inferred from a local test pass.
- **Verify:** `npm run verify`, focused profile/session tests, admin/security browser suites and owner hosted acceptance.

#### T-2.06b: Repair MFA enrollment, session notifications and bilingual controls
`status: done` `owner: engineering` `needs: T-2.04` `size: M`
- **Do:** Owner-requested regression repair after 66877e4: explicit retryable enrollment, cleanup only unfinished Lolys factors, no Auth calls awaited inside SDK notification locks, verified-factor admin gates, English/Arabic enrollment/challenge/step-up copy and schema-correct owner runbook. SEC-01, SEC-02, SEC-05 and SEC-08 remain enforced.
- **Done when:** StrictMode does not create duplicate factors; failures never show AUTH-010; customer/admin verification routes correctly; the live MFA flow is verified; the full gate and owner review pass.
- **Verify:** `npm run verify` and local database-backed admin/security E2E.

#### T-2.07: Account security
`status: done` `owner: engineering` `needs: T-2.06` `size: M`
- **Do:** `/account/security`: change password (asks for a recent sign-in; AUTH-007 if stale), change email (keep Supabase "Secure email change" on so the old and the new address must both confirm; show the neutral AUTH-010 copy), "sign out of all devices" (`signOut({ scope: 'global' })`), list of enrolled factors. Admin sessions time out after 20 idle minutes (sign out and clear caches).
- **Done when:** the idle timeout works in a unit test with fake timers; no UI can read or change another user's email; every flow shows Arabic messages with codes.
- **Verify:** `npm run test:unit`

#### T-2.08: Error framework
`status: done` `owner: engineering` `needs: T-1.10, T-2.05` `size: M`
- **Do:** `src/lib/errors.ts`: `AppError` with `code`, `ref` (8 random characters) and `params`; `toAppError(unknown)` maps Supabase Auth error codes, `hint` codes from the database, HTTP statuses and network failures to the catalogue in `docs/spec/error-codes.md`; anything unknown becomes SYS-001 with a reference. An `ErrorMessage` component shows the Arabic message and "رمز الخطأ: CODE" (plus the reference for SYS-001). Add an ESLint rule or test that forbids rendering `error.message` anywhere in `src/`. Log details to the console in development only.
- **Done when:** a table-driven test covers every code in the catalogue; a test proves raw English messages never reach the DOM.
- **Verify:** `npm run test:unit`

#### T-2.09: Step-up confirmation
`status: done` `owner: engineering` `needs: T-2.06` `size: S`
- **Do:** `useStepUp()` and `<StepUpDialog>`: before a sensitive action (QR or settings change, CSV export, permanent delete, purge of proofs) ask for a fresh authenticator code (challenge and verify), remember it for 5 minutes in memory only, and show ADM-003 when it is missing. The database still requires `aal2` on its own.
- **Done when:** unit tests cover expiry after 5 minutes and prove the confirmation is never written to storage.
- **Verify:** `npm run test:unit`

#### T-2.10: Customer notifications and suggestions
`status: done` `owner: engineering` `needs: T-4.05, T-1.23` `size: L`
- **Do:** Implement owner request in `docs/spec/owner-experience-change.md`: My Orders menu, notifications for wishlist sales/order approvals/general sales, customer suggestions and admin demand view. Split database/UI work into additive slices before implementation.
- **Done when:** Owner-scoped RLS, rate limits, bilingual UI, safe errors, retention documentation, database and UI tests pass; no fabricated notification data.
- **Verify:** `npm run db:reset && npm run db:test && npm run verify && npm run test:e2e`

#### T-2.11: Customer profile photo
`status: done` `owner: engineering` `needs: T-2.04` `size: M`
- **Do:** User-owned validated/re-encoded photo upload and replacement per `docs/spec/owner-experience-change.md`; additive schema, storage policies and cleanup.
- **Done when:** Cross-user access denied by database/storage tests; both languages/themes and upload failure paths checked.
- **Verify:** `npm run db:reset && npm run db:test && npm run verify`

#### T-2.12: Hosted authentication abuse controls
`status: todo` `owner: human` `needs: T-2.12a` `size: M`
- **Do:** Owner verifies Managed Turnstile, production hostnames/keys, Supabase CAPTCHA enforcement and endpoint limits. Confirmed plan is Free; native leaked-password protection is unavailable. See `docs/spec/store-controls-and-auth-abuse.md`; any new proxy/breach service needs an ADR before implementation.
- **Done when:** Bounded staging evidence covers direct-origin missing/forged/expired/replayed tokens, shared-IP legitimate retries, recovery/resend limits and MFA. Record remaining credential-stuffing risk and chosen breach-screening approach; no fabricated device proof or 10,000-bot test.
- **Verify:** Owner staging acceptance and configuration review; never run a production load attack.

#### T-2.12a: Reliable authentication challenge lifecycle
`status: done` `owner: engineering` `needs: T-2.04` `size: M`
- **Do:** Repair Turnstile cleanup and callback stability, discard expired/failed/consumed tokens, renew challenges for login/signup/reset/resend, reject dummy keys in production, and isolate synthetic tokens to tests. This supports SEC-05/06; it is not a custom risk engine or proof of hosted CAPTCHA enforcement.
- **Done when:** Missing/expired challenges cannot submit from the forms; retries remain usable; Strict Mode and late callbacks are safe; neutral auth responses and full verify pass. Hosted controls remain separately owner-verified.
- **Verify:** `npm run verify`; authentication lifecycle regression tests.

### Phase 3: Storefront

#### T-3.01: Catalog API
`status: done` `owner: engineering` `needs: T-2.05, T-2.08, T-1.03` `size: M`
- **Do:** `features/catalog/api.ts` and hooks: active categories (`show_on_home`, ordered by `sort_order`); best sellers (`sold_count` descending); products by category (`categories!inner(slug)` filter); product by id; search. Typed results, errors through `toAppError`, tests with a mocked client (`docs/spec/database-contract.md` lists the columns). Image fields are storage paths; add `publicImageUrl(path)` in `src/lib`.
- **Done when:** all functions are typed and unit-tested; no Supabase import exists outside `api.ts` files and `src/lib`.
- **Verify:** `npm run test:unit`

#### T-3.02: Product image, card and category tile
`status: done` `owner: engineering` `needs: T-0.08e, T-3.01` `size: M`
- **Do:** `ProductImage` (aspect-ratio box, lazy loading, fallback), `ProductCard` (image-first: 28px card, 20px inner image, discount tag, sold-out badge, price with struck-through original, add button disabled when sold out) and `CategoryTile` (full-bleed image with label chip).
- **Done when:** no layout shift while images load; sold-out items are clearly marked and cannot be added.
- **Verify:** `npm run verify`

#### T-3.03: Home page
`status: done` `owner: engineering` `needs: T-3.02, T-2.03` `size: L`
- **Do:** Hero (sale banner with text and percent from public settings, arch-framed photo, ribbon and pearl ornaments, floating product cards from best sellers, call to action), category pills, Store (category tiles with arch frames), Browse (filters, best sellers first, "load more" in steps of 12), About and delivery info using `returns_text_ar` and the settings. Anchors `#store`, `#browse`, `#about` with smooth scroll. Skeleton, empty and error states. Copy from the deck in `docs/spec/design-system.md`.
- **Done when:** all sections render from live data in Arabic RTL; the page works at 360px and 1280px in both themes; changing a public setting changes the hero without a deploy.
- **Verify:** `npm run verify` and manual check

#### T-3.04: Category page
`status: done` `owner: engineering` `needs: T-3.02` `size: M`
- **Do:** `/category/:slug` with in-stock items by default and a "show sold out" toggle; sort by popularity or price; filter state in the URL; unknown slug shows 404.
- **Done when:** reloading a filtered URL restores the same view.
- **Verify:** `npm run test:unit`

#### T-3.05: Product page
`status: done` `owner: engineering` `needs: T-3.02` `size: M`
- **Do:** Gallery (`image_url` and `extra_images`), price and discount, stock note ("only N left" at 5 or fewer), quantity stepper capped at stock, add to cart, delivery info chips, related products from the same category.
- **Done when:** the quantity cannot exceed stock; a sold-out product shows a disabled state.
- **Verify:** `npm run test:unit`

#### T-3.06: Cart
`status: done` `owner: engineering` `needs: T-3.01, T-0.08e` `size: L`
- **Do:** `CartProvider` (reducer, localStorage key `cart:v1`, stores only `{productId, quantity}`), cart drawer and `/cart` page, quantity clamped to live stock (re-validated on load), line totals from fresh product data, "log in to check out" call to action for guests.
- **Done when:** tests cover merging duplicates, clamping, persistence and removal of stale products.
- **Verify:** `npm run test:unit`

#### T-3.07: Search
`status: done` `owner: engineering` `needs: T-3.01, T-2.02` `size: M`
- **Do:** Navbar search goes to `/search?q=`; debounced; server-side `ilike` on `name` and `name_ar` with `%` and `_` escaped; empty and error states.
- **Done when:** special characters in the query do not break the request; tests cover escaping.
- **Verify:** `npm run test:unit`

#### T-3.08: SEO basics
`status: done` `owner: engineering` `needs: T-2.02` `size: S`
- **Do:** Per-route document title and description hook, Open Graph defaults, `robots.txt`, favicon and web manifest.
- **Done when:** the title changes on every route.
- **Verify:** `npm run test:unit`

#### T-3.09: Verify motion in compiled styles and repair flower hover
`status: done` `owner: engineering` `needs: T-3.02` `size: S`
- **Do:** Test actual CSS animation frames in isolated browser fixtures for both themes and writing directions; preserve petal rotation during hover growth; retain reduced-motion support.
- **Done when:** Button movement, flower rotation, theme interpolation, skeleton motion, scoped card blur and reduced-motion fallbacks pass browser tests; owner preview checked with animation effects enabled; full verification passes.
- **Verify:** `npm run verify` and `npx playwright test --config playwright.motion.config.ts` after build.

#### T-3.10: Owner-controlled storefront presentation
`status: done` `owner: engineering` `needs: T-3.03, T-5.09` `size: L`
- **Do:** Follow `docs/spec/owner-experience-change.md`: replace arch, truthful sale copy, editable bilingual hero/showcase and category shortcuts with admin control toggle; enlarge info cards on hover/focus. Split database/UI work before implementation.
- **Done when:** Admin AAL2/audit/allow-list enforced; settings persist; no false promotion; responsive visual and database tests pass.
- **Verify:** `npm run db:reset && npm run db:test && npm run verify && npm run test:e2e`

#### T-3.10a: Visible homepage repairs before the editor
`status: done` `owner: engineering` `needs: T-3.03` `size: M`
- **Do:** Replace the active HomePage arch, remove invented 50% fallback, fix About/Returns English leaks and enabled-method badges, enlarge the three informational cards on hover/focus and reveal them when reached. Existing unused StorefrontHero is a reuse candidate, not proof of implementation. See `docs/spec/owner-experience-change.md`.
- **Done when:** Actual routed page shows the changes at 320/360/1280 in both themes/languages; absent/zero promotion, long copy, touch and reduced motion behave correctly; no false sale or clipped cards; tests and verify pass. No schema changes required for this visual slice.
- **Verify:** `npm run verify`; focused homepage tests and real-route browser acceptance with recorded evidence.

#### T-3.10b: Visible admin entry and opposite product badges
`status: done` `owner: engineering` `needs: T-2.02, T-3.03` `size: S`
- **Do:** Add a visible localized storefront Admin entry for the resolved admin role through existing MFA guards. Position offer/sold-out badges opposite the wishlist control with generated logical CSS. The persistent mouse editor remains T-3.10, not satisfied by a navigation link. See `docs/spec/owner-experience-change.md`.
- **Done when:** Guest/customer/admin loading and resolved states behave correctly; offer and heart bounding boxes do not intersect at 320/360/1280 in either direction; controls remain accessible; actual-route checks and verify pass.
- **Verify:** `npm run verify`; focused role/navigation tests and compiled-CSS plus actual-route collision checks.

#### T-3.10c: Persistent storefront and policy content contract
`status: done` `owner: engineering` `needs: T-5.09, T-1.23` `size: L`
- **Do:** Split additive content contract work into bounded migrations/RPC slices per `docs/spec/store-controls-and-auth-abuse.md`: bilingual hero/image/featured item/category shortcuts, footer branding/labels/contacts and full policy bodies. Preserve private payment settings and approved business content.
- **Done when:** AAL2, allow-lists, audit, bounded text and storage/reference validation, coherent saves and stale-edit detection pass pgTAP; types regenerated; existing content and RLS preserved. Docker availability is required before implementation.
- **Verify:** `npm run db:reset && npm run db:test && npm run db:types && npm run verify`

#### T-3.10d: Shared bilingual storefront content editor
`status: done` `owner: engineering` `needs: T-3.10c` `size: M`
- **Do:** Build one lazy editor for Settings and the homepage mouse control, using the audited content API. Include image upload, product search, category ordering, bilingual content, safe preview, conflict handling and cache invalidation. Public rendering follows as a separate T-3.10e/T-5.15 slice.
- **Done when:** Authorized admins can edit and persist the document; drafts survive conflicts, protected writes remain server-enforced, and editor tests/verify pass.
- **Verify:** `npm run verify`

#### T-3.10e: Publish storefront content to customer routes
`status: done` `owner: engineering` `needs: T-3.10c, T-3.10d` `size: M`
- **Do:** Render the published bilingual hero, image, featured product, category shortcuts, storefront copy, footer labels/order and policy bodies on the existing customer routes. Keep audited route fallbacks when a field is empty and keep catalogue prices, stock and payment settings live.
- **Done when:** Published values are visible in both languages, unsafe or incomplete content remains escaped and bounded, selected featured products remain active database records, all five policy routes remain reachable, and focused plus full verification pass.
- **Verify:** `npm run verify` and focused homepage/policy tests.

#### T-3.10f: Restore hosted homepage editor availability
`status: done` `owner: engineering` `needs: T-3.10c, T-3.10d` `size: M`
- **Do:** Diagnose the reported homepage edit failure using read-only evidence. Preserve the inline mouse editor and server-controlled AAL2 writes. Handle missing content setup explicitly in both languages without fabricated settings, false saves or dashboard redirects; provide an owner-run schema check and recovery path.
- **Done when:** Missing row/function, retry, retained draft and homepage publishing have regression evidence; verify passes; owner resolves the hosted setup and confirms publication remains on the homepage. Live data and private payment settings stay unchanged during testing.
- **Verify:** `npm run verify`, focused content-editor tests, local browser checks, owner hosted setup audit and publish acceptance.

#### T-3.11: Explicit site motion preference
`status: done` `owner: engineering` `needs: T-3.09` `size: M`
- **Do:** Implement the owner's new explicit request: Full animations by default even with device animations off; visitor-selectable Reduced and Follow device modes. Use a persisted effective policy shared by CSS/JS, replacing conflicting direct OS guards without breaking dialogs, touch behavior, skeletons or visible content. See the latest owner follow-up.
- **Done when:** OS-reduced + Full animates; explicit Reduced suppresses decorative motion; Follow device responds to OS changes; reload/storage-denied/rapid-dialog cases pass; accessible bilingual control and full verify pass. No forced animation after a visitor selects Reduced.
- **Verify:** `npm run verify`; browser motion-policy matrix including reduced-motion emulation and actual routes.

#### T-3.11b: Footer-only motion control
`status: done` `owner: engineering` `needs: T-3.11` `size: S`
- **Do:** Owner correction on 2026-10-18: remove motion controls from the hamburger menu; retain the accessible bilingual selector in the footer and its persisted Full/Reduced/Follow-device behavior.
- **Done when:** Menu no longer contains the selector, footer remains operable, navigation/motion regressions and verify pass.
- **Verify:** `npm run verify`; existing navigation and motion tests.

#### T-3.12: Complete routed interface language coverage
`status: done` `owner: engineering` `needs: T-2.02, T-3.03` `size: L`
- **Do:** Localize complete Returns, Shipping, Terms, Privacy and Contact pages; audit every public/account/admin route and its validation/error/loading/empty states, accessible names and metadata. Preserve approved policy meaning; report unsupported claims. Split implementation by route groups as needed; protect initial bundle budget with route-lazy policy copy.
- **Done when:** Route-by-route English/Arabic evidence includes full body content and errors, no Arabic interface fallback in English, correct lang/dir and persistent language after navigation/refresh; no invented business/legal policy; verify and actual-route review pass.
- **Verify:** `npm run verify`; route localization tests and browser acceptance table per `docs/spec/owner-experience-change.md`.

### Phase 4: Checkout and orders

#### T-4.01: Delivery options API
`status: done` `owner: engineering` `needs: T-2.05, T-1.03` `size: S`
- **Do:** Hooks for governorates (Arabic names first) and the available methods and fees for a governorate (`delivery_fees`).
- **Done when:** a governorate with no rows returns an empty list; tests cover it.
- **Verify:** `npm run test:unit`

#### T-4.02: Checkout with location details and payment choice
`status: done` `owner: engineering` `needs: T-3.06, T-4.01, T-2.04, T-2.08, T-1.18` `size: L`
- **Do:** Arabic checkout form with the customer's location details: full name, mobile (Egyptian format, normalised to `01xxxxxxxxx`), optional second mobile, governorate, city or center, district, street and building, floor, apartment, nearby landmark, delivery notes; prefilled from the profile. Delivery method cards (available methods only, with the fee). Payment method cards (cash on delivery and InstaPay QR, only the methods enabled in public settings). Order summary labelled as an estimate. Submit calls `rpc('place_order', ...)` with `p_payment_method` and `p_ship`; map errors by `hint`. COD goes to the confirmation page; InstaPay goes to the payment screen (T-4.06). Requires login.
- **Done when:** validation and error mapping are unit-tested; both payment paths work against the local stack; field lengths match the database limits.
- **Verify:** `npm run test:unit` and manual check

#### T-4.03: Order confirmation and my orders
`status: done` `owner: engineering` `needs: T-4.02` `size: M`
- **Do:** `/order/:id/thanks`; `/account/orders` list and detail with a status timeline, a payment status chip, tracking number or representative name and phone, items with the price paid, and a cancel button for pending orders (`cancel_my_order`).
- **Done when:** cancelling a pending order updates the UI and the stock; the button is hidden for other states and for InstaPay orders under review.
- **Verify:** `npm run test:unit`

#### T-4.04: Account page
`status: done` `owner: engineering` `needs: T-2.04, T-3.01` `size: M`
- **Do:** Edit name, mobiles and the saved location details (never the role). Show total spent and favourite item from `customer_stats`. Link to `/account/security`.
- **Done when:** saving updates the profile; no role field exists in the form or payload.
- **Verify:** `npm run test:unit`

#### T-4.05: Favorites
`status: done` `owner: engineering` `needs: T-3.02, T-2.04` `size: M`
- **Do:** Bow-shaped heart toggle on cards and the product page (guests are asked to log in), `/account/favorites`, optimistic updates with rollback.
- **Done when:** a failed write rolls back the toggle; tests cover it.
- **Verify:** `npm run test:unit`

#### T-4.06: InstaPay QR payment flow
`status: done` `owner: engineering` `needs: T-4.02, T-1.18, T-1.17` `size: L`
- **Do:** `/pay/:orderId` for `instapay_qr` orders: the QR from public settings (until real images exist, the placeholder `public/placeholders/instapay-qr.svg`), the InstaPay address, the exact amount, the order reference to write in the transfer note, short Arabic steps and a deadline countdown. Proof upload: JPEG, PNG or WebP, 5 MB or less, checked by file signature (magic bytes) and not only the extension, re-encoded in the browser (this strips metadata), uploaded to the private bucket `payment-proofs/{user_id}/{order_id}/{uuid}.jpg` or `.webp`, then `rpc('submit_payment_proof', ...)` with the transfer reference. Status chips: بانتظار الدفع، قيد المراجعة، تم تأكيد الدفع، مرفوض (re-upload allowed before the deadline).
- **Done when:** unit tests cover signature checks and error mapping (UPL-001, UPL-002, PAY-001 to PAY-005); a renamed HTML or SVG file is refused; upload paths never contain user-controlled names.
- **Verify:** `npm run test:unit`

#### T-4.07: E2E: storefront to order
`status: done` `owner: engineering` `needs: T-4.03, T-4.06, T-1.09` `size: L`
- **Do:** Playwright with a global setup that resets the local database and creates test users (customer and admin) using the local stack's keys. Scenarios: guest browses and the cart persists; register and log in; COD checkout succeeds and stock decreases; oversell shows the translated stock message; unavailable delivery method is refused; cancelling a pending order restores stock; InstaPay order shows the QR placeholder, accepts a valid image and refuses a renamed non-image, and moves to "قيد المراجعة"; an unpaid InstaPay order expires (test hook shortens the window) and restores stock. Add the `e2e` CI job.
- **Done when:** the suite passes locally and in CI in under 10 minutes. Ask the owner to add `e2e` to the required checks.
- **Verify:** `npm run test:e2e`

#### T-4.08: Saved postal code and order snapshot
`status: done` `owner: engineering` `needs: T-4.02, T-1.23` `size: M`
- **Do:** Owner correction: required text postal code with final database NOT NULL and non-empty/format validation for complete saved delivery addresses and new order snapshots, not Egypt-Post-only. Preserve leading zeros, account creation before address entry and existing order facts; use additive expand/backfill/contract without fabricated defaults. See `docs/spec/owner-experience-change.md`.
- **Done when:** Final required-address/order contract rejects null/blank codes server-side; signup, legacy-data migration, saved-address opt-out and old immutable snapshots remain valid; generated types and address/RLS/checkout regression tests pass. Missing genuine backfill data is documented, never hidden by fake codes.
- **Verify:** `npm run db:reset && npm run db:test && npm run db:types && npm run verify`

#### T-4.08b: Postal database integration and historical updates
`status: done` `owner: engineering` `needs: T-4.02, T-1.23` `size: M`
- **Do:** Repair the failing postal code database fixtures and legacy UPDATE constraints without weakening required new-address validation. Preserve uniform auth errors, order/stock assertions and existing migrations. Reopen T-4.08 until integration evidence is available.
- **Done when:** Existing order, approval, RLS, payment and stock tests run with valid postal fixtures; legacy orders can progress, unrelated profile edits work, new missing codes are rejected, generated types match and concurrency passes. Hosted legacy backfill remains owner work.
- **Verify:** `npm run db:reset && npm run db:test && npm run db:test:concurrency && npm run db:types && npm run verify`

### Phase 5: Admin

#### T-5.01: Admin shell
`status: done` `owner: engineering` `needs: T-2.06, T-2.07` `size: M`
- **Do:** Lazy-loaded `/admin/*` chunk, sidebar rail with Arabic labels, `RequireAdmin` requiring an `aal2` session, the idle timeout from T-2.07, a 403 view (AUTH-011) for customers and the MFA-required view (ADM-002) for an admin at `aal1`, responsive RTL layout.
- **Done when:** a customer opening `/admin` sees the 403 view and the admin chunk is not downloaded; an admin at `aal1` is sent to MFA.
- **Verify:** `npm run test:unit`

#### T-5.02: Products list
`status: done` `owner: engineering` `needs: T-5.01, T-3.01` `size: M`
- **Do:** Table with search; filters for category, active, archived and stock; inline stock edit through a small dialog (new quantity and a reason, validated, optimistic with rollback); active toggle.
- **Done when:** stock cannot go below 0; errors roll the value back and show a mapped message.
- **Verify:** `npm run test:unit`

#### T-5.03: Product form and images
`status: done` `owner: engineering` `needs: T-5.02, T-1.19` `size: L`
- **Do:** Create, edit, archive, restore and delete products. Fields: Arabic name and description (plain text only), category select, price, discount 0 to 100, featured toggle, active toggle, main image and gallery (add, reorder, replace, remove). Upload to `product-images/products/{productId}/{uuid}.webp` after client-side resize to 1200 px at most and re-encode (WebP when the browser can encode it, otherwise JPEG with the matching extension). Images only; store the storage path, never a full URL. "Delete permanently" uses `admin_delete_product` and works only for never-ordered products, otherwise offer "Archive". Never send generated columns.
- **Done when:** a unit test proves the payload builder omits generated columns; deleting an ordered product shows ADM-004 and offers to archive; non-images are refused (UPL-001).
- **Verify:** `npm run test:unit` and manual check

#### T-5.04: Categories admin
`status: done` `owner: engineering` `needs: T-5.01, T-1.19` `size: M`
- **Do:** Add a category (Arabic name, slug suggested then validated), change its tile image, show or hide it on the home page, reorder, archive, delete. Deleting a category that has products requires choosing another category to move them to (`admin_delete_category`); an empty category deletes directly. Slug pattern `^[a-z0-9]+(-[a-z0-9]+)*$`.
- **Done when:** moving products on delete works; ADM-005 and ADM-006 are mapped; tests cover the validators.
- **Verify:** `npm run test:unit`

#### T-5.05: Orders admin
`status: done` `owner: engineering` `needs: T-5.01, T-1.10` `size: L`
- **Do:** List with status and payment-status filters and search; detail with customer, location details, items and payment; status path pending, confirmed, shipped, delivered, and cancel from any state; tracking number (Egypt Post) and representative name and phone; confirm dialogs; map errors by `hint`. Payment review is T-5.08.
- **Done when:** an invalid transition is unavailable in the UI and rejected by the database; tests cover the allowed-transition helper.
- **Verify:** `npm run test:unit`

#### T-5.06: Customers admin
`status: done` `owner: engineering` `needs: T-5.01` `size: M`
- **Do:** Table from `customer_stats` with search; the role is shown read-only. There is no UI to create, promote or demote admins (owner SQL only, see the runbook).
- **Done when:** a grep check in `verify` finds no write to `profiles.role` and no `admin_set_role` call anywhere in `src/`.
- **Verify:** `npm run verify`

#### T-5.07: Delivery fees admin
`status: done` `owner: engineering` `needs: T-5.01, T-4.01` `size: M`
- **Do:** Grid of governorate x method. Add, update and remove a fee; empty cells read "غير متاح"; validation of 0 or more.
- **Done when:** removing a fee makes that method unavailable at checkout.
- **Verify:** `npm run test:unit`

#### T-5.08: Payment review
`status: done` `owner: engineering` `needs: T-5.05, T-1.18, T-2.09` `size: L`
- **Do:** `/admin/payments`: queue of orders `under_review` (oldest first) with amount, reference, deadline and the proof image through a short-lived signed link (60 seconds, never stored); approve or reject with a note (`admin_review_payment`); filters; a "purge old proofs" action (step-up) that deletes proofs for orders delivered longer ago than the retention period through the Storage API and clears the path.
- **Done when:** approving marks the order paid and the customer's order page shows it; rejecting lets the customer resubmit; signed links expire; purge works on seed data; every action is audited.
- **Verify:** `npm run test:unit`

#### T-5.09: Site settings
`status: done` `owner: engineering` `needs: T-5.01, T-1.17, T-2.09` `size: L`
- **Do:** `/admin/settings`: shop info, WhatsApp and phone, announcement bar, hero text and sale percent, enabled payment methods, InstaPay address and QR image (replace with preview), returns text. Each save calls `admin_update_setting`. QR, payment methods and limits ask for step-up. Show the latest changes from the audit log. Ship the placeholder QR (`public/placeholders/instapay-qr.svg`) until the real images exist (H-10).
- **Done when:** changing the sale percent updates the storefront hero; the QR can be replaced and the old file is removed; unknown keys show ADM-008; tests cover the validators.
- **Verify:** `npm run test:unit`

#### T-5.10: Audit log viewer
`status: done` `owner: engineering` `needs: T-5.01, T-1.16` `size: M`
- **Do:** `/admin/audit`: read-only table with filters (date, entity, actor, action), a readable before and after view, and a "recent sensitive changes" panel for the dashboard. No edit or delete controls.
- **Done when:** entries from other admin screens appear; a grep check in `verify` finds no write to `audit_log` anywhere in `src/`.
- **Verify:** `npm run verify`

#### T-5.11: CSV export
`status: done` `owner: engineering` `needs: T-5.02, T-5.05, T-5.06, T-2.09` `size: M`
- **Do:** Export buttons for products, orders, customers and the audit log. UTF-8 with BOM so Excel shows Arabic; the date in the file name. **Formula injection:** any cell starting with `=`, `+`, `-`, `@`, tab or carriage return is prefixed with a single quote. Exports need a step-up confirmation because they contain customer data.
- **Done when:** unit tests check the BOM, quoting and formula neutralisation.
- **Verify:** `npm run test:unit`

#### T-5.12: E2E: admin
`status: done` `owner: engineering` `needs: T-5.03, T-5.04, T-5.05, T-5.07, T-5.08, T-5.09, T-5.10, T-5.11, T-4.07` `size: L`
- **Do:** Scenarios: an admin at `aal1` cannot load admin data, and after MFA can; create a category with an image, add a product to it, see both on the storefront; set stock to 0 and see the sold-out badge; archive, restore and delete rules; order lifecycle seen by the customer; InstaPay payment approve and reject; QR replacement asks for step-up and leaves an audit entry; non-admins are blocked; CSV export neutralises a product named `=cmd|...`.
- **Done when:** the suite passes locally and in CI.
- **Verify:** `npm run test:e2e`

#### T-5.13: Admin workspace usability repair
`status: done` `owner: engineering` `needs: T-5.01, T-5.02, T-5.03` `size: M`
- **Do:** Full-width admin area, right collapsible sidebar, accessible mobile drawer, photo selection from thumbnail, remove duplicate product actions, clip table corners and handle missing analytics. See `docs/spec/owner-experience-change.md`.
- **Done when:** Upload failure preserves previous photo; navigation and analytics regressions covered; responsive LTR/RTL in both themes verified without changing MFA/database authority.
- **Verify:** `npm run verify && npm run test:e2e`

#### T-5.13b: Order and payment review navigation
`status: done` `owner: engineering` `needs: T-5.05, T-5.08, T-6.02` `size: M`
- **Do:** Link pending dashboard card to filtered orders, order payment information to exact payment review, show under-review count in payment navigation. See `docs/spec/owner-experience-change.md`.
- **Done when:** Links select correct filters/order; empty and failed count do not misrepresent review status; admin alone confirms payment through existing RPC.
- **Verify:** `npm run verify && npm run test:e2e`

#### T-5.13c: Responsive header, switch and social menu repairs
`status: done` `owner: engineering` `needs: T-5.01, T-5.02, T-2.02` `size: M`
- **Do:** Owner correction on 2026-10-17: place dashboard title and adjacent toggle physically right; keep header reachable during mobile scrolling; align Active switch in both directions; include supplied TikTok, Instagram and WhatsApp links in all user menus with icon-only narrow presentation and accessible names. Keep admin content scroll independent and mobile menus within viewport.
- **Done when:** Real-component controls tested in Arabic/English for guest/customer/admin; compiled-CSS checks at 320/360/1280 in both themes verify geometry, containment and scrolling; full verify and database-backed E2E pass. No auth/payment authority changes.
- **Verify:** `npm run verify && npm run test:e2e`; offline fixture checks described in `scripts/README.md`.

#### T-5.13d: Responsive regression evidence
`status: done` `owner: engineering` `needs: T-5.13c` `size: S`
- **Do:** Split regression fixtures and review evidence from T-5.13c to keep each checkpoint near the 400-line review limit. Export real rendered components without credentials; test narrow/desktop geometry, scrolling, both languages/themes and exact social destinations. Record unavailable database checks explicitly.
- **Done when:** Component and compiled-CSS tests pass; full verify passes; browser screenshots reviewed; database-backed E2E and remote review evidence recorded before claiming the parent repair complete.
- **Verify:** `npm run verify && npm run test:e2e`; fixture commands in `scripts/README.md`.

#### T-5.13e: Admin sidebar, drawer and page transitions
`status: done` `owner: engineering` `needs: T-5.01, T-5.02` `size: M`
- **Do:** Animate physical-right sidebar collapse/expansion and mobile dialog entry/exit, preserve modality/focus and persistent header/shell, animate only inner page content and reset its scroll on pathname navigation. Localize admin loading and use visible skeleton geometry. See `docs/spec/owner-experience-change.md`.
- **Done when:** Open/close and rapid reversal work after scrolling on phones; hidden links are not tabbable; focus returns; route changes preserve shell/session; both languages/themes and reduced motion pass visible checks and verify.
- **Verify:** `npm run verify`; responsive/motion regressions plus actual admin-route browser acceptance.

#### T-5.13f: Language-dependent admin navigation placement
`status: done` `owner: engineering` `needs: T-5.01, T-5.02` `size: S`
- **Do:** Latest owner correction supersedes physical right for both languages: English sidebar/header toggle on left, Arabic on right, drawer slides from matching edge. Preserve collapse, independent content scrolling, modality/focus and session. Update old right-only assertions instead of removing them.
- **Done when:** Geometry and slide direction match language in expanded/collapsed/open-drawer states; live language switch and route navigation preserve focus/state; both themes and phone/desktop checks pass.
- **Verify:** `npm run verify`; admin responsive/motion tests and actual-route language-switch acceptance.

#### T-5.14: Verify owner InstaPay recipient and QR
`status: done` `owner: engineering` `needs: T-4.06, T-5.09` `size: S`
- **Do:** Inspect the actual `ip/ip.jpeg` and verify its decoded recipient; verify asset delivery and prepare owner-reviewed settings correction to `alaa.ahm9624@instapay`; follow `docs/spec/payment-flow-change.md` and `docs/spec/owner-experience-change.md`. A public file URL is not private merely because its setting has RLS.
- **Done when:** Owner confirms correct merchant QR in authenticated post-approval flow; no public QR or invented payment URI; payment review remains authoritative.
- **Verify:** `npm run verify && npm run test:e2e`

#### T-5.15: Complete bilingual footer and policy editor
`status: done` `owner: engineering` `needs: T-3.10c` `size: L`
- **Do:** Settings edits footer branding, labels/order, contact details and full Terms/Privacy/Returns/Shipping/Contact copy using the persistent content contract. Reuse the homepage editor contract; no raw HTML or frontend-only saves. See `docs/spec/store-controls-and-auth-abuse.md`.
- **Done when:** Full policy routes and footer reflect saved content in both languages after reload/in another session; unauthorized writes fail; malformed content, cache invalidation and narrow-screen behavior tested. No invented policy promises.
- **Verify:** `npm run verify && npm run test:e2e`; local database permission regression tests.

#### T-5.16: Generated themed InstaPay QR from Admin Settings
`status: done` `owner: engineering` `needs: T-5.09, T-5.14` `size: M`
- **Do:** Generate a brand-styled QR directly from the official InstaPay payment share link in Settings (`docs/spec/payment-flow-change.md`). Accept and validate verified HTTPS ipn.eg share links against recipient handle; generate sharp, high-contrast dark-on-cream QR symbols with four-module quiet zone, decorative pink framing, and offline local generation (no third-party encoders); save address/link pair via AAL2-protected audited operation; deliver private payment link to approved orders via `get_payment_instructions`; provide localized "Open InstaPay" deep link for mobile same-device checkout; reject malformed links and lookalikes.
- **Done when:** Settings validates and saves official payment link with AAL2; generated QR accurately decodes to the exact saved link; customer payment page renders themed QR and mobile deep link after approval only; malformed/mismatched links rejected; unit, database, and verify pass without exceeding initial bundle budget.
- **Verify:** `npm run db:test && npm run verify`

### Phase 6: Dashboard

#### T-6.01: Dashboard data
`status: done` `owner: engineering` `needs: T-5.01, T-1.03` `size: S`
- **Do:** Hook for `admin_dashboard(p_from, p_to)`. Parse the JSON with a Zod schema (`docs/spec/database-contract.md` lists the shape). Presets 7, 30, 90 days and a custom range.
- **Done when:** a malformed response produces a handled error; tests cover parsing.
- **Verify:** `npm run test:unit`

#### T-6.02: Dashboard UI
`status: done` `owner: engineering` `needs: T-6.01` `size: L`
- **Do:** KPI cards; daily chart (booked versus delivered); breakdowns by status, delivery method and governorate; top products and customers; low-stock list linking to the product edit form. Recharts loaded lazily inside the admin chunk. Skeleton, empty and error states.
- **Done when:** the admin chunk is the only place the chart library appears (`check:bundle`); figures match the database for the seed data.
- **Verify:** `npm run build && npm run check:bundle`

#### T-6.03: Chart accessibility and export
`status: done` `owner: engineering` `needs: T-6.02` `size: S`
- **Do:** Text summaries or table fallback for each chart, `aria-label`s, print-friendly styles, CSV of the daily series.
- **Done when:** axe reports no serious issues on the dashboard.
- **Verify:** `npm run test:e2e`

### Phase 7: Quality and security hardening

#### T-7.01: Arabic copy review and RTL QA
`status: done` `owner: engineering` `needs: T-5.12, T-6.03, T-2.03` `size: L`
- **Do:** The owner or a native speaker reviews every string in `ar.json` against the voice rules in `docs/spec/design-system.md` (address form O-17); fix wording and plurals. RTL visual QA with Playwright screenshots of home, category, product, cart, checkout, the InstaPay screen, orders, admin products and the dashboard in both themes. Audit logical properties and mirrored icons. Check that phone numbers, emails and order numbers stay left-to-right.
- **Done when:** the owner signs off the copy table (H-11); screenshots exist and show no overlap, clipped text or reversed numbers.
- **Verify:** `npm run check:i18n && npm run test:e2e`

#### T-7.02: Accessibility pass
`status: done` `owner: engineering` `needs: T-5.12, T-6.03` `size: M`
- **Do:** axe checks in Playwright for home, category, product, cart, checkout, the InstaPay screen, orders, admin products and the dashboard, in both themes. Fix critical and serious findings. Record a keyboard-only walkthrough in `docs/launch-checklist.md`.
- **Done when:** axe reports no critical or serious issues; the walkthrough is complete.
- **Verify:** `npm run test:e2e`

#### T-7.03: Performance pass
`status: done` `owner: engineering` `needs: T-5.12, T-6.03` `size: M`
- **Do:** Meet the budgets: initial JS 200 KB gzip or less, largest contentful paint 2.5 s or less on throttled mobile for Home and Category (local preview), no image layout shift, route-level code splitting verified, fonts subset and preloaded. Document image guidelines (WebP, about 1200 px, about 200 KB).
- **Done when:** `check:bundle` enforces the JS budget; measurements are recorded in the PR.
- **Verify:** `npm run build && npm run check:bundle`

#### T-7.04: Security review and headers
`status: done` `owner: engineering` `needs: T-5.12, T-6.03, T-1.22, T-2.08` `size: L`
- **Do:** Walk the checklist in `docs/spec/security-model.md` (section 11) and every SEC-xx control. Add `public/_headers` with a strict Content Security Policy (own origin, the Supabase project URL for `connect-src`, Supabase Storage for `img-src`, Cloudflare Turnstile's domain for its script and frame, no inline scripts: use hashes) plus `frame-ancestors 'none'`, HSTS, `X-Content-Type-Options: nosniff`, Referrer-Policy and Permissions-Policy. Review the Supabase Security Advisor output and every `rpc` input. Write the results to `docs/security-review.md`.
- **Done when:** the review lists each control with its evidence and any follow-up; the browser console shows no CSP violations on any page; the Security Advisor has no unexplained warnings.
- **Verify:** `npm run db:test && npm run check:secrets && npm run check:sql`

#### T-7.05: Supply-chain hardening
`status: done` `owner: engineering` `needs: T-0.12` `size: M`
- **Do:** Run `npm ci --ignore-scripts` in CI (allow-list the few packages that need install scripts), add `npm audit signatures`, a license check, a lockfile check that only the expected registry host appears, and a check that every GitHub Action is pinned to a full SHA. Write `docs/runbooks/dependencies.md`: how to review a new dependency (maintainers, install scripts, size, alternatives).
- **Done when:** CI fails when an action is unpinned or the lockfile points to an unexpected registry.
- **Verify:** open a PR and read the checks

#### T-7.06: Static analysis (Semgrep)
`status: done` `owner: engineering` `needs: T-0.06` `size: M`
- **Do:** Add a `sast` job running Semgrep with a maintained TypeScript and React ruleset plus project rules in `.semgrep/`: forbid `dangerouslySetInnerHTML`, `innerHTML`, `eval`, `new Function`, rendering `error.message`, `fetch` to hosts outside an allow-list, and any mention of `service_role`. Fail on high severity.
- **Done when:** a planted violation of each project rule fails the job.
- **Verify:** open a PR and read the checks

#### T-7.07: Dynamic scan (OWASP ZAP baseline)
`status: done` `owner: engineering` `needs: T-1.12, T-7.04` `size: M`
- **Do:** Add `zap.yml`: weekly and manual OWASP ZAP baseline scan against the staging site only (passive checks, never production). Upload the report as a private artifact. Add a rules file for triaged findings.
- **Done when:** a clean report or a triaged list exists and no high finding is open.
- **Verify:** run the workflow against staging

#### T-7.08: Security end-to-end tests
`status: done` `owner: engineering` `needs: T-5.12, T-2.08, T-4.06` `size: L`
- **Do:** Playwright suite `e2e/security/`: an unknown email and a wrong password give the same message, status and request count; the same neutral message for reset and sign-up; an admin without MFA cannot load admin data; a customer cannot read another customer's order or proof by id; uploads of renamed HTML or SVG are refused; a product name containing script and SQL text renders as plain text; CSV export neutralises formulas; sensitive actions ask for step-up; no CSP violations.
- **Done when:** the suite passes in CI.
- **Verify:** `npm run test:e2e -- e2e/security`

#### T-7.08b: CI authentication and verification regression repair
`status: doing` `owner: engineering` `needs: T-7.08` `size: M`
- **Do:** Repair owner-reported formatting, SEO provider and checkout accessibility failures. Remove production webdriver CAPTCHA shortcuts, load the actual provider script, isolate widget simulation in Playwright, and restore the original performance limits. Preserve SEC-05/06/07/18 and real local Auth/DB requests.
- **Done when:** Unit coverage, verify and the affected E2E suites pass with no skipped assertions or relaxed gates; PR CI evidence is recorded.
- **Verify:** `npm run verify`; `npm run test:unit:coverage`; `npm run test:e2e`.

#### T-7.08c: Repair current browser fixtures and startup CSP
`status: doing` `owner: engineering` `needs: T-7.08b` `size: M`
- **Do:** Align browser fixtures with required postal codes, generated QR accessibility and named form controls. Authorize the exact motion startup script hash without broadening script execution; check every inline startup script.
- **Done when:** Admin, storefront, RTL and security journeys pass with real local Auth/database requests; CSP audit visits authenticated admin screens; verify passes.
- **Verify:** `npm run verify`, `npm run test:e2e -- e2e/admin.spec.ts e2e/storefront-order.spec.ts e2e/rtl-qa.spec.ts e2e/security/security.spec.ts`.

#### T-7.03b: Restore mobile loading performance
`status: doing` `owner: engineering` `needs: T-7.03` `size: M`
- **Do:** Repair the mobile loading waterfall and layout shifts exposed after restoring the original performance checks during T-7.08b. Keep navigation animations, brand typography, the 200 kB initial JS budget and existing LCP/CLS thresholds.
- **Done when:** Home and category pass LCP <= 2500 ms and CLS <= 0.1 under the existing mobile throttle; accessibility and verify pass.
- **Verify:** `npm run test:e2e -- e2e/performance.spec.ts`; `npm run verify`.

#### T-7.09: Claude Security scans
`status: todo` `owner: human` `needs: T-7.04, T-7.08` `size: M`
- **Do:** In Claude Code, open the repository and run the Claude Security skill: **Scan codebase** at medium effort. Triage every finding into a GitHub issue (fix, accept with a reason, or false positive) and re-scan after fixes. From then on run **Scan changes** on every PR that touches a security-sensitive path. Keep the `CLAUDE-SECURITY-*/` report folders out of git and out of public repositories. The scan complements SAST, dependency scanning and review; it does not replace them.
- **Done when:** no unresolved high or critical finding remains and the triage list is recorded in `docs/security-review.md`.
- **Verify:** the report and the triage list

#### T-7.10: Incident response and key rotation runbook
`status: done` `owner: engineering` `needs: T-7.04` `size: M`
- **Do:** Write `docs/runbooks/incident-response.md`: the first 15 minutes (disable sign-ups, switch to the maintenance message, revoke sessions), how to rotate every secret listed in `docs/spec/security-model.md` section 8, how to restore from backup, whom to inform and what to tell customers, and a post-incident review template. Include playbooks for "suspected stolen admin account" and "QR code swapped".
- **Done when:** the owner has read it and a tabletop run-through is logged in the Work log.
- **Verify:** manual review

#### T-7.11: Privacy and legal pages
`status: done` `owner: engineering` `needs: T-2.02, T-3.03` `size: M`
- **Do:** Build Arabic pages for the privacy policy, terms of sale, shipping and returns, and contact. Add a storage notice that matches what the site really stores (theme and cart only, no tracking). Add a migration with `admin_anonymize_customer(p_user_id)` (admin, step-up, audited) that clears personal fields on the profile and on that customer's orders while keeping totals, and write `docs/runbooks/data-requests.md` (export a customer's data, anonymise on request, disable the login in the Supabase dashboard). Texts come from the owner and a legal professional (H-12); the retention schedule comes from O-14.
- **Done when:** the pages are linked from the footer and checkout; the data-request procedure works on staging with a test customer.
- **Verify:** manual review and `npm run db:test`

### Phase 8: Launch

#### T-8.01: Auth email and hardening runbooks
`status: done` `owner: engineering` `needs: T-2.04` `size: M`
- **Do:** Write `docs/runbooks/auth-email.md`: why custom SMTP is required (the built-in sender is limited to 2 emails per hour; with custom SMTP the default limit is 30 new users per hour, see Supabase's production checklist), the settings to fill in, redirect URLs for staging and production, and a test procedure. Write `docs/runbooks/auth-hardening.md`, a tick-list for the Supabase Auth settings: Turnstile on, email confirmation on, secure email change on, minimum password length 10, anonymous sign-ins off, TOTP MFA enabled, exact redirect URLs only, unused providers off, leaked-password protection if the plan allows (verify). Check that the app shows clear "check your email", "resend" and "link expired" states.
- **Done when:** both runbooks are complete and the UI states have tests.
- **Verify:** `npm run test:unit`

#### T-8.02: Configure auth email
`status: todo` `owner: human` `needs: T-8.01, T-1.11` `size: M`
- **Do:** Choose an SMTP provider (O-04), configure it in Supabase for staging and production, set site and redirect URLs, keep email confirmation on (O-05).
- **Done when:** sign-up, confirmation and password reset arrive in a real inbox on staging.
- **Verify:** follow the test procedure in the runbook

#### T-8.03: Production setup
`status: todo` `owner: human` `needs: T-1.12, T-1.13, T-7.04, T-8.01` `size: M`
- **Do:** Run `db-production.yml` for the first push. Tick every item in `docs/runbooks/auth-hardening.md`. Confirm the limits on both storage buckets. Schedule `expire_unpaid_orders()` with `pg_cron` (or confirm the manual button). Confirm the Cloudflare Production variables. Check that opening `/category/earrings` directly returns the app (single-page-app fallback; Pages serves `index.html` for unknown paths when there is no top-level `404.html`, so verify it). Review the Security Advisor.
- **Done when:** production loads, deep links work, the schema matches staging and the checklist is ticked.
- **Verify:** open the production URL and a deep link

#### T-8.04: Real data
`status: todo` `owner: human` `needs: T-8.03` `size: M`
- **Do:** Follow `first-admin.md` and `delivery-fees.md`. Enter categories, real delivery fees and representative coverage (H-05), the InstaPay address and QR image (H-10), products and photos (H-06).
- **Done when:** the admin can log in with two factors and the storefront shows the real catalogue.
- **Verify:** manual check

#### T-8.05: Keep-alive workflow (only if staying on a free plan)
`status: done` `owner: engineering` `needs: T-1.12` `size: S`
- **Do:** `.github/workflows/keepalive.yml`, scheduled weekly, sends one request to the REST URL with the public key (secrets `PRODUCTION_URL`, `PRODUCTION_ANON_KEY`). Document that free projects pause after a week without activity. Mark `skip` if the production plan is a paid one (O-11).
- **Done when:** the workflow is reviewed and the owner decides whether to enable it.
- **Verify:** review the workflow file

#### T-8.06: Backup and restore runbook
`status: done` `owner: engineering` `needs: T-5.11, T-1.12` `size: M`
- **Do:** Write `docs/runbooks/backup-restore.md`: the plan's own backups if any, a weekly CSV export from the admin screens, a `supabase db dump` procedure for the owner, a backup before every production DB push, and a restore rehearsal on staging.
- **Done when:** the restore rehearsal succeeded on staging and is recorded.
- **Verify:** manual review

#### T-8.07: Monitoring and plan decision
`status: done` `owner: engineering` `needs: T-8.06` `size: M`
- **Do:** Write `docs/runbooks/monitoring.md`: an external uptime check on the home page and a light REST endpoint; alerts for site down, Supabase usage above 80% of plan limits, forecast job failed, Dependabot alerts and expired InstaPay orders; the maintenance message (setting `announcement_ar`). Write the plan-decision memo for O-11 comparing free and paid options (backups, pausing, limits), with current prices read from the vendor pricing page on the day.
- **Done when:** the memo and runbook are complete; the owner creates the monitor and confirms alerts arrive.
- **Verify:** manual review

#### T-8.08: Load and resilience test
`status: done` `owner: engineering` `needs: T-5.12, T-1.12` `size: M`
- **Do:** k6 scripts in `perf/` for browsing and checkout against staging only (never production), with a realistic ramp. Thresholds: p95 under 800 ms for reads. Check the query plans of the hot queries and the indexes. Confirm rate limits behave. Write `docs/perf-report.md`.
- **Done when:** the thresholds are met or the report lists the fixes made.
- **Verify:** run the scripts against staging

#### T-8.09: Admin onboarding and break-glass
`status: todo` `owner: human` `needs: T-2.06, T-1.14, T-8.03` `size: M`
- **Do:** Follow `docs/runbooks/admin-onboarding.md`: create each admin with owner SQL, enroll the authenticator on two devices, test a lock-out recovery (the owner removes a factor in the Supabase dashboard), store a recovery contact.
- **Done when:** every admin is enrolled on two devices and the recovery test is recorded.
- **Verify:** the recorded test

#### T-8.10: Soft launch
`status: todo` `owner: human` `needs: T-8.04, T-7.01, T-7.02, T-7.03, T-7.07, T-7.09, T-7.10, T-7.11, T-8.02, T-8.06, T-8.07, T-8.08, T-8.09` `size: L`
- **Do:** Place about 10 real orders end to end on phones (both delivery methods; cash on delivery and InstaPay with a real transfer). Check stock, statuses, tracking details, payment review and the dashboard. Sign off using `docs/launch-checklist.md` and the pre-launch checklist in `docs/spec/security-model.md`.
- **Done when:** every checklist item is ticked and no blocking issue remains.
- **Verify:** the signed checklist

#### T-8.11: Operations runbook
`status: done` `owner: engineering` `needs: T-8.06` `size: S`
- **Do:** Write `docs/runbooks/weekly.md`: dashboard, pending and expired InstaPay orders, audit log review, forecasts and reorder list, Supabase usage against plan limits, backups, dependency alerts, and what to do when something breaks. Link it from the README.
- **Done when:** the runbook is complete and linked.
- **Verify:** manual review

### Phase 9: AI analytics

#### T-9.01: Analytics database foundation
`status: done` `owner: engineering` `needs: T-1.21, T-1.18, T-1.09` `size: L`
- **Do:** Migration (S31). Schema `analytics` with views `sales_daily` and `stock_daily`; tables `calendar`, `forecast_runs`, `sales_forecasts`, `forecast_metrics`, `basket_pairs`, `cohort_retention`; view `forecast_accuracy`. Roles `analytics_reader` and `analytics_writer` with no access to `public` tables. No personal data in any object. The admin UI reads results only through admin-only functions in `public` (such as `admin_get_forecasts`), never by exposing the `analytics` schema. Record the CI connection method for the restricted roles in an ADR (verify what Supabase supports).
- **Done when:** pgTAP proves the role boundaries; the views return correct sums for the seed data; the `analytics` schema is not reachable through the REST API.
- **Verify:** `npm run db:test`

#### T-9.02: Python project and synthetic data
`status: done` `owner: engineering` `needs: T-0.06` `size: L`
- **Do:** Create `analytics/` as laid out in `docs/spec/analytics-plan.md` section 11: `pyproject.toml`, lockfile, ruff, pytest, `config.toml` (gates and defaults), CLI skeleton, and `synthetic.py` generating realistic shop data (trend, weekly pattern, Ramadan and Eid bumps, promotions, intermittent items, stock-outs, fake-order noise) with a fixed seed. Add the `analytics` CI job and the scripts `analytics:install`, `analytics:test`.
- **Done when:** `npm run analytics:test` passes; the generator is deterministic and its output exercises every cleaning rule.
- **Verify:** `npm run analytics:test`

#### T-9.03: Features and calendar
`status: done` `owner: engineering` `needs: T-9.02` `size: M`
- **Do:** `calendar.py`: Hijri conversion for Ramadan and both Eids, Mother's Day, Valentine's Day, Black Friday, back-to-school, with a committed official-dates table to cross-check. `features.py`: lags, rolling statistics, calendar, discount, `in_stock_fraction`. Cleaning functions from the plan (censoring, winsorising, exclusion rules).
- **Done when:** unit tests cover event dates for the next three years against the committed table, prove no future data leaks into features, and cover each cleaning rule.
- **Verify:** `npm run analytics:test`

#### T-9.04: Baselines and backtesting
`status: done` `owner: engineering` `needs: T-9.03` `size: M`
- **Do:** `models/baselines.py` (seasonal naive, 28-day moving average), `backtest.py` (rolling-origin folds), metrics (WAPE, MASE, pinball loss, bias) and a report table.
- **Done when:** a golden test on synthetic data reproduces known metric values; a property test proves no fold sees future data.
- **Verify:** `npm run analytics:test`

#### T-9.05: Statistical and intermittent models
`status: done` `owner: engineering` `needs: T-9.04` `size: L`
- **Do:** `models/statistical.py` (AutoETS, AutoTheta) and `models/intermittent.py` (Croston SBA, TSB, ADIDA) with `statsforecast`; conformal 80% intervals; coverage reporting.
- **Done when:** on synthetic data the chosen model beats seasonal naive by at least 5% WAPE on shop series, and interval coverage is within 10 points of 80%.
- **Verify:** `npm run analytics:test`

#### T-9.06: Optional global ML model
`status: done` `owner: engineering` `needs: T-9.05` `size: L`
- **Do:** Only if the owner approves through an ADR once there are at least 6 months of data and 30 active products: a LightGBM global model with lag, rolling, calendar, price, discount and stock features, direct multi-horizon, compared with the statistical models in backtests. Otherwise mark this task `skip`.
- **Done when:** the ADR exists; if built, the model beats the best statistical model in backtests, otherwise it stays disabled.
- **Verify:** `npm run analytics:test`

#### T-9.07: Selection, gates and output validation
`status: done` `owner: engineering` `needs: T-9.05` `size: M`
- **Do:** `select.py`: best model per series, the 5% rule, optional combination, readiness gates from config, fallbacks and statuses (`ok`, `preliminary`, `insufficient_data`), and output validation (finite, not negative, nothing above 5 times the historical maximum, hierarchy within tolerance).
- **Done when:** unit tests cover each gate, fallback and validation failure.
- **Verify:** `npm run analytics:test`

#### T-9.08: Weekly forecast workflow and writes
`status: done` `owner: engineering` `needs: T-9.07, T-9.01, T-1.12` `size: L`
- **Do:** `write.py` and `cli.py run --env staging|production` write `forecast_runs`, `sales_forecasts` and `forecast_metrics` through `analytics_writer`, idempotent per day. Add `.github/workflows/forecast.yml` (weekly and manual, 30-minute timeout, secrets per environment, no personal data in logs).
- **Done when:** a staging run on synthetic data fills the tables; rerunning on the same day replaces rather than duplicates; a failed validation writes nothing.
- **Verify:** run the workflow against staging

#### T-9.09: Accuracy tracking and drift alert
`status: done` `owner: engineering` `needs: T-9.08` `size: M`
- **Do:** Implement `forecast_accuracy` and the weekly check from section 9 of the plan: a 4-week rolling WAPE more than 20% worse than seasonal naive for 2 weeks switches the display to the baseline and sets a flag the admin banner reads.
- **Done when:** a simulated drift on synthetic data triggers the flag and it clears when accuracy recovers.
- **Verify:** `npm run analytics:test`

#### T-9.10: Admin forecast and reorder screens
`status: done` `owner: engineering` `needs: T-9.08, T-5.01, T-2.08` `size: L`
- **Do:** `/admin/forecast` in Arabic: a chart with history, forecast and the 80% band for the shop, a category or a product; badges for preliminary data and not enough data (ANL-001); a reorder list with days of cover, reorder point and suggested quantity (formulas in the plan); stock-risk and dead-stock lists. Data comes only through the admin-only functions from T-9.01.
- **Done when:** tests cover the formulas and badges; a customer or an admin at `aal1` receives nothing.
- **Verify:** `npm run test:unit`

#### T-9.11: Descriptive analyses and Analytics page
`status: done` `owner: engineering` `needs: T-9.01, T-9.08, T-5.01` `size: L`
- **Do:** `insights/` (RFM, basket, cohorts) written by the job to the aggregate tables; SQL views for the other analyses in section 8 of the plan; the `/admin/analytics` page; groups of fewer than 5 customers merge into "أخرى"; CSV export through step-up.
- **Done when:** each analysis matches hand-computed numbers on synthetic data and returns no personal data.
- **Verify:** `npm run analytics:test && npm run test:unit`

#### T-9.12: Model card and analytics runbook
`status: done` `owner: engineering` `needs: T-9.09, T-9.10, T-9.11` `size: M`
- **Do:** Write `docs/analytics/model-card.md` (data, models, metrics, limits, retraining routine) and `docs/runbooks/analytics.md` (how to add a model, run backtests, read a failed job, switch to the baseline by hand).
- **Done when:** the owner can explain from the model card what the forecast does and does not know.
- **Verify:** manual review

#### T-9.13: Go-live of production forecasts
`status: todo` `owner: human` `needs: T-9.12, T-8.10` `size: S`
- **Do:** After launch, once the readiness gates are met on real data, review the backtest report with the engineering team, then enable the production `forecast.yml` schedule and the admin page.
- **Done when:** the first production run is reviewed and its accuracy tracking is visible.
- **Verify:** review the first run

---

#### T-9.14: Upcoming occasion reminders for admins
`status: done` `owner: engineering` `needs: T-9.03, T-2.10` `size: L`
- **Do:** Expose the existing calendar through an AAL2-only API, show upcoming events in Forecast, and add deduplicated in-app admin reminders with configurable advance notice and read/dismiss state. See `docs/spec/store-controls-and-auth-abuse.md`.
- **Done when:** Cairo date boundaries, year rollover, uncertain/reviewed holiday dates, no sales history, duplicate generation and unauthorized access tested. Reminders never invent uplift, change prices automatically or activate production forecasting.
- **Verify:** `npm run db:reset && npm run db:test && npm run db:types && npm run analytics:test && npm run verify && npm run test:e2e`

#### T-9.15a: Gated forecast dataset contract
`status: done` `owner: engineering` `needs: T-9.01, T-9.10` `size: M`
- **Do:** Add the AAL2-only aggregate CSV dataset RPC, regenerated types and validated client API. Use the 56-day/30-valid-order gate and privacy rules in docs/spec/forecast-export-change.md. Split the user interface into T-9.15b to keep review size bounded.
- **Done when:** Permissions, readiness boundaries, valid-order filtering, weighted prices, zero-sale days and identifier exclusion pass pgTAP; generated types and safe response validation are available for the UI.
- **Verify:** npm run db:reset, db:test, db:types and verify.

#### T-9.15b: Bilingual forecast CSV download
`status: done` `owner: engineering` `needs: T-9.15a` `size: M`
- **Do:** Add the Forecast screen's disabled/progress/ready download control using the database contract. Recheck readiness regularly and at download, use formula-safe CSV and existing mapped errors, and explain current-snapshot limitations in both languages.
- **Done when:** Seven UI/API tests cover bilingual disabled state, actual CSV content, formula protection, missing setup, changed permission/readiness and malformed results. Full verify passes.
- **Verify:** npm run verify.

## Appendix A: Task format and the roadmap tool

Task block (the tool ignores fenced code blocks, so this example is not a task):

```
#### T-<phase>.<nn>: Title
`status: todo|doing|done|blocked|skip` `owner: engineering|human` `needs: T-x.yy, T-x.zz | none` `size: S|M|L`
- **Do:** ...
- **Done when:** ...
- **Verify:** `command` or manual check
```

- IDs are never reused. Size guide: S about an hour, M about half a day, L about a day; split anything that exceeds about 400 changed lines.
- `blocked` requires an Appendix G row naming the task. `skip` requires the owner's decision, logged.
- A task starts at `#### T-<phase>.<nn>: ...`; the next non-empty line holds the metadata code spans; the block ends at the next heading of level 4 or higher.

`scripts/roadmap.mjs` commands:

| Command | Behaviour |
|---|---|
| `status` | Counts per phase and overall (todo, doing, done, blocked, skip) |
| `next` | Prints the full block of the first task by ID with status `todo`, owner `engineering`, and every `needs` entry `done` or `skip`. If none: lists tasks waiting on a human and tasks waiting on unfinished dependencies. Exit code 0. |
| `check` | Validates: unique, well-formed IDs; allowed status, owner, size; every `needs` refers to an existing ID; no cycles; each block has **Do**, **Done when**, **Verify**; the ID's phase matches the nearest `Phase N` heading. Prints line numbers and exits 1 on error. |
| `set <id> <status>` | Rewrites the status span in place. Refuses `done` if a dependency is not `done` or `skip`. Refuses `blocked` unless Appendix G mentions the ID. |

---

## Appendix B: Contributor resources

- [Engineering commands](scripts/README.md)
- [Security policy](SECURITY.md)
- [Documentation and runbooks](docs/README.md)

## Appendix C: Pull request template

```markdown
## Task
T-x.yy: title

## What changed
-

## How I verified it
Commands run and their results:

## Checklist
- [ ] Every "Done when" item is true; Verify commands pass
- [ ] `npm run verify` passes
- [ ] Tests added or updated (pgTAP for DB changes; types regenerated)
- [ ] No secrets, no .env content, no stray console.log
- [ ] UI: Arabic RTL, light and dark, 360px and 1280px checked
- [ ] Roadmap status and Work log updated; docs or ADR updated if needed

## Security note (required for security-sensitive paths)
SEC-xx controls touched, and what could go wrong:

## Screenshots (UI changes)

## Risks and follow-ups
```

---

## Appendix D: ADR template

```markdown
# ADR-NNNN: Title
- Status: proposed | accepted | superseded by ADR-XXXX
- Date: YYYY-MM-DD
- Task: T-x.yy

## Context
What forces the decision.

## Decision
What we chose, in one paragraph.

## Alternatives considered
Short list with why not.

## Consequences
What gets easier, what gets harder, what to watch.
```

---

## Appendix E: Spec index

| File | What it defines | Used by |
|---|---|---|
| `docs/spec/security-model.md` | Threat model, SEC-xx controls, auth and admin design, checklists | T-0.12, T-1.15 to T-1.22, T-2.04 to T-2.09, Phase 5, Phase 7, Phase 8 |
| `docs/spec/error-codes.md` | Error code catalogue, Arabic messages, mappings | T-1.10, T-2.08 and every UI task |
| `docs/spec/database-contract.md` | Tables, functions, settings, storage, role rights, test scenarios S1 to S31 | Phases 1 and 3 to 6, Phase 9 |
| `docs/spec/design-system.md` | Brand, light and dark tokens, typography, RTL rules, ornaments, Arabic copy deck | T-0.07, T-0.08, UI tasks, T-7.01 |
| `docs/spec/analytics-plan.md` | Forecasting and analysis plan | Phase 9 |

---

## Appendix F: npm scripts

| Script | Command or purpose |
|---|---|
| `dev`, `build`, `preview` | Vite (`build` runs the type check first) |
| `lint`, `format`, `format:check`, `typecheck` | ESLint, Prettier, TypeScript |
| `test:unit` | `vitest run` |
| `test:e2e` | `playwright test` |
| `verify` | `lint` + `typecheck` + `test:unit` + `build` (the gate before every commit) |
| `db:start`, `db:stop` | `supabase start`, `supabase stop` |
| `db:reset` | `supabase db reset` (migrations + seed) |
| `db:test` | `supabase test db` |
| `db:test:concurrency` | `bash supabase/tests/concurrency.sh` |
| `db:types` | `supabase gen types typescript --local > src/types/database.types.ts` |
| `roadmap`, `roadmap:next`, `roadmap:check` | `node scripts/roadmap.mjs` (see Appendix A) |
| `check:secrets`, `check:bundle`, `check:i18n`, `check:migrations`, `check:sql` | the matching scripts in `scripts/` |
| `analytics:install` | install the Python environment for `analytics/` |
| `analytics:test` | `ruff check analytics` and `pytest analytics` |
| `analytics:forecast` | manual forecast run against staging (`python -m lolys_analytics.cli run --env staging`) |

---

## Appendix G: Logs

### Work log

The [previous work log](https://github.com/HassanG04/ecommerce-lolys-shop/blob/09f518e827580d870cd081cd26157ec3e0ffd9aa/roadmap.md#appendix-g-logs) preserves the detailed implementation history. Record new blockers and owner-approved exceptions here using the format in Appendix A.

| Date | Task | Who | Summary | PR |
|---|---|---|---|---|
| 2026-10-09 | T-0.02 | Owner | Approved compatible TypeScript 6 and ESLint 9 versions (OD-001). | — |
| 2026-10-14 | T-0.10, T-0.13 | Project records | Recorded branch protection and repository security settings at the time of setup. | — |
| 2026-10-14 | T-0.11, T-1.11, T-1.13 | Project records | Recorded Cloudflare Pages and the staging and production Supabase projects. | — |
| 2026-10-17 | T-4.08, T-4.07, T-5.12 | Owner | Confirmed testing of ordering, approval, payment, shipping, permissions, stock and database behavior. | — |
| 2026-10-29 | T-3.10f | Owner | Confirmed that the homepage editor opened, published bilingual changes and retained them after reload. | — |
| 2026-12-16 | T-8.11 | Engineering | Consolidated pending repairs and organized project documentation. | [#72](https://github.com/HassanG04/ecommerce-lolys-shop/pull/72), [#78](https://github.com/HassanG04/ecommerce-lolys-shop/pull/78) |
| 2026-12-16 | T-8.11 | Engineering | Retired automated development instructions and moved the owner decisions, content specification and hosted database reports into the documentation library. | — |

### Owner decisions

| ID | Question | Task | Needed from | Status |
|---|---|---|---|---|
| OD-001 | Approve compatible TypeScript 6 / ESLint 9 exception; latest majors conflict with required plugins (docs/adr/owner-decisions.md). | T-0.02 | owner | approved 2026-10-09 |
| H-07 | GitHub remote supplied: https://github.com/HassanG04/SaaS_Accessories (public). | T-0.01, T-0.06 | owner | resolved 2026-10-09, updated 2026-10-14 |
| OD-004 | Database postal code enforcement, order snapshot, and signup lifecycle (docs/adr/owner-decisions.md). | T-4.08 | owner | documented 2026-10-18 |

### Decisions (ADR index)

| ADR | Title | Status |
|---|---|---|
| 0001 | Stack and versions | accepted; OD-001 approved by owner |
| 0002 | Bilingual interface | accepted under OD-003 |
| 0003 | Analytics CI connection method for restricted roles | accepted (T-9.01) |
| 0004 | Analytics stack and synthetic time series pipeline | accepted (T-9.02) |
| 0005 | Evaluation and activation policy for global ML (LightGBM) model | accepted (T-9.06) |
