<p align="center">
  <img src="docs/design/brand/lolys.jpeg" alt="Lolys' Accessories &amp; Home — bows, pearls and gifts in cream and blush" width="380" />
</p>

<h1 align="center">Lolys' Accessories &amp; Home</h1>

<p align="center">
  <strong>أشياء لطيفة لأسلوبك ومساحتك</strong><br />
  <em>Cute things for your style &amp; space</em>
</p>

<p align="center">
  An Arabic-first online shop for accessories and homeware in Egypt. Customers can shop in Arabic or English, pay on delivery or use InstaPay, and track orders from checkout to delivery.
</p>

<p align="center">
  <a href="#system--cloud-architecture">Architecture</a> ·
  <a href="#order--instapay-payment-workflow">Order workflow</a> ·
  <a href="#cicd-quality--security-pipeline">CI/CD pipeline</a> ·
  <a href="#demand-forecasting--analytics-pipeline">Demand forecasting</a> ·
  <a href="#local-development">Local setup</a>
</p>

---

## How the shop works

Lolys sells directly to customers. The owner manages the catalogue, reviews orders and arranges delivery. Customers can save an address once and reuse it on their next purchase.

- **Shopping** — Search by product, browse by category, save favourites and return to a persistent cart.
- **Store management** — Update featured items, bilingual homepage content, stock, delivery fees and offers.
- **Customer feedback** — Review suggestions and wishlist interest alongside sales when planning the next restock.
- **Accessibility** — Switch between Arabic and English, right-to-left and left-to-right layouts, light and dark themes, and reduced motion.

## System & Cloud Architecture

```mermaid
flowchart LR
    Customers[Customers] --> Store[Storefront]
    Owner[Store owner] --> Workspace[Shop management]
    Store --> Services[Commerce services]
    Workspace --> Services
    Services --> Data[Catalogue and orders]
```

| Area       | Tools                                     | Purpose                                                    |
| ---------- | ----------------------------------------- | ---------------------------------------------------------- |
| Storefront | React, TypeScript, Vite, Tailwind CSS     | Responsive shopping and bilingual layouts                  |
| Hosting    | Cloudflare Pages                          | Deliver the web application                                |
| Commerce   | Supabase, PostgreSQL                      | Manage accounts, product information, inventory and orders |
| Analytics  | Python, pandas, NumPy                     | Summarise sales and evaluate demand forecasts              |
| Quality    | GitHub Actions, Vitest, Playwright, pgTAP | Test the interface, business rules and database behaviour  |

## Order & InstaPay Payment Workflow

The shop calculates prices, delivery fees and available stock at checkout. Customers choose a payment method and can follow the order from their account.

```mermaid
flowchart TD
    Checkout[Checkout] --> Method{Payment method}
    Method -->|InstaPay| Review[Owner reviews the order]
    Review -->|Approved| Payment[Customer makes the transfer]
    Review -->|Declined| Cancelled[Order cancelled]
    Payment --> Confirmation[Owner confirms payment]
    Confirmation --> Delivery[Shipping and delivery]
    Method -->|Cash on delivery| Delivery
    Delivery -->|Cash orders| Collection[Payment on delivery]
```

For InstaPay orders, the customer receives payment instructions after approval. The owner confirms the transfer before dispatch. For cash orders, the customer pays on delivery.

## CI/CD, Quality & Security Pipeline

```mermaid
flowchart LR
    Change[Proposed change] --> Quality[Code quality]
    Quality --> Tests[Automated tests]
    Tests --> Review[Review]
    Review --> Release[Release]
```

The test suite covers shopping, checkout, accessibility, permissions and inventory consistency. One important case is two customers ordering the last unit at the same time. Only one order should reserve it.

## Demand Forecasting & Analytics Pipeline

The owner can use sales history to plan inventory. For example, a product with no sales during a stockout may still be in demand. The analysis considers stock availability alongside sales, discounts and seasonal events.

```mermaid
flowchart LR
    History[Sales and stock history] --> Models[Candidate models]
    Models --> Evaluation[Historical backtests]
    Evaluation --> Forecast[Demand estimates]
    Forecast --> Planning[Owner reviews restocking]
```

- **Steady sales** — Compare simple baselines with statistical time-series models.
- **Occasional sales** — Evaluate intermittent-demand models for items that sell irregularly.
- **Longer histories** — Evaluate optional gradient-boosted trees when there is enough data.
- **Evaluation** — Train on earlier periods and compare predictions with later sales. Keep current wishlist counts separate from historical training data.

Production forecasting requires sufficient sales history, backtesting and owner approval. The owner decides what to reorder, how to price products and when to run a sale.

## Local Development

Use the project's pinned Node.js version and a separate development environment. Keep credentials and customer data out of the repository.

```sh
npm ci --ignore-scripts
npm run dev
```

Run `npm run verify` to check the code, run the unit and tooling tests, and build the application.

## Maintenance

- [Weekly operations checklist](docs/runbooks/weekly.md)
- [Report a security concern privately](SECURITY.md)
