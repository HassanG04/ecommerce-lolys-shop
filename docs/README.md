# Lolys documentation

For a tour of the storefront and admin screens, start with the [project portfolio](project/Finale.md).
For a local installation, follow the [development guide](runbooks/local-dev.md).

| I want to…               | Start here                                                                                                                                                       |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Understand a purchase    | [Architecture and diagrams](project/architecture.md) · [Approval and payment flow](spec/payment-flow-change.md) · [Database contract](spec/database-contract.md) |
| Operate the shop         | [Weekly checklist](runbooks/weekly.md) · [Runbooks](runbooks/README.md) · [Launch checklist](launch-checklist.md)                                                |
| Change the interface     | [Design system](spec/design-system.md) · [Copy review](qa/arabic-copy-review.md) · [Screenshots](qa/rtl/)                                                        |
| Review access and errors | [Security model](spec/security-model.md) · [Error catalogue](spec/error-codes.md) · [Security review](security-review.md)                                        |
| Understand forecasting   | [Analytics plan](spec/analytics-plan.md) · [Model card](analytics/model-card.md) · [Operations](runbooks/analytics.md)                                           |
| Contribute               | [Project setup](../README.md#local-development) · [Roadmap](../roadmap.md) · [Specifications](spec/) · [Architecture decisions](adr/)                            |

## Project history

See the [progress report](project/progress.md) for a dated overview and the
[roadmap](../roadmap.md) for task status.

- [Owner decisions](adr/owner-decisions.md)
- [Storefront content specification](spec/storefront-content.md)
- [Hosted schema inventory, October 26](db/hosted-inventory-2026-10-26.md)
- [Hosted feature status, October 29](db/hosted-features-2026-10-29.md)

The [original plan](Accessories_Store_Project_Plan.docx), [design demo](design/demo/),
[brand artwork](design/brand/), [earlier specification drafts and combined SQL](archive/originals/)
and [split SQL reference](db/initial-sql/) preserve the supplied materials.
The maintained analytics plan and security model live in [spec](spec/).

**Do not run the archived SQL against a live shop.** Use the
[migration history](../supabase/migrations/) and the [database deployment guide](runbooks/deploy-db.md).
