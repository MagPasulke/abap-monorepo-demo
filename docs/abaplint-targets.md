# abaplint targets

Targets are planned values the code base should reach over time. They are measured with the same configuration for all eleven packages, so the clean and the poor packages can be compared directly.

## What targets are in abaplint.app

Source: [abaplint.app documentation](https://docs.abaplint.app/abaplint-app-documentation.pdf) (January 2026), chapters 5.3, 7 and 8.

- **`rules`** must hold. Findings set a failed status on the pull request.
- **`targetRules`** are goals. They sit next to `rules` in `abaplint.json`, do not fail the pull request and show up as observations (check `abaplint / observations`, neutral status, never failed). Developer and reviewer decide to fix or defer.
- **Insights** are generated daily for the default branch only. The *Target Rules* page charts target findings over time; adding a target rule causes a spike. The *Method Length* and *Method Complexity* pages draw a target line and print "N of M methods (x%) fulfill the target".

## Chosen targets

Baseline measured locally on 2026-12-05 with `@abaplint/cli` 2.120.134 (1,666 issues, same as the abaplint.app check on PR #2). Method figures from `@abaplint/core` statistics: 230 methods, 47 of them in test classes.

| Target                        | Baseline                                        | Target       | Why                                                                                   |
|-------------------------------|-------------------------------------------------|--------------|---------------------------------------------------------------------------------------|
| `method_length`               | max 217 statements, 224 of 230 methods ≤ 65     | ≤ 65         | Clean packages have at most 8 statements. Misses: PRICING 5 methods (87 to 217 statements), BILLING `zcl_mono_demo_billing_run` 1 method (68). STOCK and the LEGACY forms/function modules stay below 65 |
| `cyclomatic_complexity`       | max 42, 224 of 230 methods ≤ 10                 | ≤ 10         | Clean packages are at 1. Misses: PRICING 5 methods, BILLING `run_dunning` (12)        |
| `cyclic_oo`                   | 2 findings (BILLING ↔ STOCK)                    | 0            | The package cycle `ZCL_MONO_DEMO_INVOICE` ↔ `ZCL_MONO_DEMO_STOCK_LEDGER`               |
| `obsolete_statement`          | 118 findings, all LEGACY                        | 0            | Obsolete statements in the procedural reports                                         |
| `db_operation_in_loop`        | 14 (LEGACY 7, PRICING 3, STOCK 3, BILLING 1)    | 0            | God-class and legacy symptom with performance impact                                  |

The clean packages (CORE, CALC, TEXT, SHAPES, ORDER, MASTER) have zero target findings; all 146 target findings are in the poor packages.

`method_length` and `cyclomatic_complexity` stay in `rules` with the default ceilings (100 statements, complexity 20) and appear again in `targetRules` with the stricter values. The other three rules moved from `rules` to `targetRules`, so they are reported once, as observations. Local issue count for `rules`: 1,666 → 1,532.

Missing unit tests have no abaplint rule. Track them on the Insights pages *Unit Tests* and *Lines vs Unit Tests* instead. The same holds for the UTILS hub class: use *Package Coupling*.

## Which findings a pull request shows

Observed on PR #3 (2026-12-05): observations list **all target findings in the files a pull request changes**, including findings that existed before. Findings in untouched files are not listed.

- A pull request that changes only `abaplint.json` and docs: 0 observations.
- A test commit that added one obsolete `ADD` in a clean CALC class and one blank line in the PRICING god class: 14 observations, the new `obsolete_statement` finding plus all 13 existing target findings of the PRICING class (5 × complexity, 5 × method length, 3 × database operation in loop). The test commit was reverted.

The same run shows that abaplint.app applies the rule options inside `targetRules`: method length was reported against 65 statements, complexity against 10.

## Workflow

1. A pull request shows target findings as observations. Fix them when touching the code, or defer.
2. After the merge, the daily Insights run updates the trend on *Target Rules*, *Method Length*, *Method Complexity*, *Average Complexity* and *Average Method Length*.
3. Tighten over time: lower a target once most code fulfils it, move a target rule to `rules` once it has zero findings, so it cannot come back.

## Unverified

- **Source of the method length / complexity target line.** The documentation does not say where `target_method_length` and `target_cyclomatic_complexity` (REST `/rest/stats/<owner>/<repo>`) come from. In four public repositories they match the `rules` settings: abapGit 110/25, abapOpenChecks 100/30, abaplint-sci-client and abap-opentelemetry 100/20 (rule enabled with defaults). None of them uses `targetRules`. Check after the first Insights run on `main`: target line 65 / 10 means `targetRules` wins, 100 / 20 means the values come from `rules`. In the second case, lower the `rules` values or remove the rules from `rules` to get a 65 / 10 line.
- Insights may count methods differently than the local statistics above.
