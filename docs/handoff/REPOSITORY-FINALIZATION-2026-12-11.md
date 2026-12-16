# Repository finalization — 11 December 2026

## Scope and safety

The owner explicitly requested publishing the cleaned workspace, merging useful branches into main and closing obsolete branches. This authorizes this consolidation. Repository review and CI rules stay intact. Hosted database changes are never run by this session. Existing main-triggered workflows and Cloudflare integration may run after an authorized merge.

Starting main: `5457fc9ccfc27c38d9129d3975ebf2dfe94f10c8`. Initial inventory: 20 remote branches, 18 open PRs and 19 local branches. The cleaned README branch was `11f63b8`.

Every initial local and remote branch tip is preserved under `backup/finalize-2026-12-11/local/<branch>` or `backup/finalize-2026-12-11/remote/<branch>`. These 39 tags were pushed before cleanup. An ignored local Git bundle also preserves the pre-consolidation refs.

## Branch disposition

Ahead/behind is measured against the starting main, before consolidation.

| Remote branch                                            | Tip       | Ahead / behind | Existing PR                                                      | Disposition                                                                                                                                             |
| -------------------------------------------------------- | --------- | -------------- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `agent/T-2.06c-hosted-feature-installer`                 | `53cacc3` | 3 / 0          | [#67](https://github.com/HassanG04/ecommerce-lolys-shop/pull/67) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `agent/T-2.06c-hosted-schema-audit`                      | `253cd63` | 4 / 1          | [#56](https://github.com/HassanG04/ecommerce-lolys-shop/pull/56) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `agent/T-3.09-cozy-storefront`                           | `bcfa9a8` | 8 / 5          | None                                                             | Archive obsolete prototype. Later main implements the requested motion/editor and security repairs. Re-merging this version would restore old behavior. |
| `agent/T-3.10f-hosted-content-editor`                    | `c501bb9` | 1 / 1          | [#61](https://github.com/HassanG04/ecommerce-lolys-shop/pull/61) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `agent/T-8.11-branch-cleanup`                            | `4b53b5b` | 1 / 2          | [#54](https://github.com/HassanG04/ecommerce-lolys-shop/pull/54) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `agent/T-9.15a-forecast-csv`                             | `d42bff3` | 6 / 0          | [#63](https://github.com/HassanG04/ecommerce-lolys-shop/pull/63) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `agent/T-9.15b-forecast-csv-ui`                          | `122b62a` | 10 / 0         | [#64](https://github.com/HassanG04/ecommerce-lolys-shop/pull/64) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/github_actions/actions/setup-node-7.2.0`     | `b324068` | 1 / 0          | [#70](https://github.com/HassanG04/ecommerce-lolys-shop/pull/70) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/github_actions/actions/setup-python-7.1.0`   | `63c4606` | 1 / 0          | [#58](https://github.com/HassanG04/ecommerce-lolys-shop/pull/58) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/github_actions/supabase/setup-cli-3.2.0`     | `52c26af` | 1 / 0          | [#69](https://github.com/HassanG04/ecommerce-lolys-shop/pull/69) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/cross-spawn-7.1.2`              | `f146d2c` | 1 / 0          | [#71](https://github.com/HassanG04/ecommerce-lolys-shop/pull/71) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/react-19.3.1`                   | `968b832` | 1 / 1          | [#57](https://github.com/HassanG04/ecommerce-lolys-shop/pull/57) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/react-i18next-17.1.9`           | `3b9b021` | 1 / 1          | [#59](https://github.com/HassanG04/ecommerce-lolys-shop/pull/59) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/tanstack/react-query-5.104.5`   | `0d89549` | 1 / 1          | [#60](https://github.com/HassanG04/ecommerce-lolys-shop/pull/60) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/undici-8.12.3`                  | `af26b76` | 1 / 0          | [#66](https://github.com/HassanG04/ecommerce-lolys-shop/pull/66) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/vitest/coverage-v8-5.0.5`       | `30d83b7` | 1 / 2          | [#52](https://github.com/HassanG04/ecommerce-lolys-shop/pull/52) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/vitest-5.0.5`                   | `e67a766` | 1 / 2          | [#51](https://github.com/HassanG04/ecommerce-lolys-shop/pull/51) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/npm_and_yarn/zod-4.6.7`                      | `61ce453` | 1 / 0          | [#65](https://github.com/HassanG04/ecommerce-lolys-shop/pull/65) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `dependabot/pip/analytics/pandas-gte-2.2.0-and-lt-4.0.0` | `b9fcc96` | 1 / 2          | [#48](https://github.com/HassanG04/ecommerce-lolys-shop/pull/48) | Integrate and validate on the consolidation branch, then retire source branch.                                                                          |
| `main`                                                   | `5457fc9` | 0 / 0          | None                                                             | Keep default branch                                                                                                                                     |

The CSV UI branch contains the CSV database branch. The README cleanup is included. The interview guide is excluded from the proposed main tree, although the initial consolidation history and a backup tag contain it. Older local implementation branches retain backup tags. Their fixes are superseded by squash-merged main repairs.

## Conflict resolution and compatibility

Follow-up on December 16: PR #73 (`4b6a9b8`) was opened after the inventory. Its TypeScript ESLint and minimatch updates are already in the consolidated lockfile. Its remote tip has a separate backup tag under the same prefix.

- Preserve both work-log/progress entries. Keep task statuses and human-owned decisions unchanged.
- Merge the October 26 schema-permission migration before the October 29 CSV migration. Neither rewrites a merged migration.
- Carry the CSV-generated database type declaration, and require CI database type parity. Local Supabase/Docker stacks remain retired at the owner’s request.
- Preserve all editor and forecast translation additions.
- Pair React and React DOM at 19.3.1; pair Vitest and its coverage provider at 5.0.5. Individual dependency branches split these pairs and failed.
- Reconcile the combined lockfile and perform a clean dependency installation before testing.
- The initial combined install reported nine npm advisories (seven moderate, two high). Updated existing react-router-dom to 7.18.7 and typescript-eslint to 8.75.0 within their current major versions. The updated install reports zero vulnerabilities.
- Keep dependency workflow actions pinned to commit hashes, with their comments corrected to the selected versions.

## Verification

[The initial combined run](https://github.com/HassanG04/ecommerce-lolys-shop/actions/runs/48827363150) passed eight of nine CI jobs on `14c11bc`. The initial JavaScript download measured 200,057 compressed bytes against a 200,000-byte limit. Letting Vite split query helpers by usage reduced the local build to 199,869 bytes across three initial chunks. The budget is unchanged.

## GitHub controls

Main uses ruleset 25090411: prevent deletion/force pushes; require a PR, resolved conversations, one approving review, and up-to-date static/unit/build/roadmap/secrets/db/e2e/sast checks. Only squash merges are enabled in repository settings. Do not disable these controls for cleanup.

## Recovery

Recover a branch with `git switch -c recovered/<name> backup/finalize-2026-12-11/remote/<name>`. Source PRs are closed as superseded only after their commits have been preserved on the pushed consolidation branch. The obsolete prototype is recoverable from its backup tag.

## Merge record

[PR #72](https://github.com/HassanG04/ecommerce-lolys-shop/pull/72) merged as `f7fd652`.
All 11 checks passed on `7a8f713`. The finalization closed 19 superseded
reviews and retired 20 source branches. The 41 recovery tags include the
original branch tips, PR #73 and the final integrated commit.
