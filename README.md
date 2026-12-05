# abap-monorepo-demo

Demo repository for [ZMONO – ABAP monorepo builder](https://github.com/MagPasulke/abap-monorepo-builder).

The SAP report `ZMONO_IMPORT` moved eleven ABAP packages from an SAP system into this one Git repository: one abapGit repository per package, all on the same remote, pushed to a shared branch and finished with a single pull request. No manual abapGit work per package.

## How it was created

Selection screen of `ZMONO_IMPORT` on an ABAP Platform trial system (A4H):

![Selection screen of ZMONO_IMPORT](docs/images/selection-screen.png)

| Parameter    | Value                                                  |
|--------------|--------------------------------------------------------|
| Packages     | `$ZMONO_DEMO*`                                         |
| Git URL      | `https://github.com/MagPasulke/abap-monorepo-demo.git` |
| Folder logic | `PREFIX`                                               |
| Top folder   | `a4h`                                                  |

Result: 11 of 11 components imported, one commit per component, one pull request.

![Result of ZMONO_IMPORT: 11 components pushed, pull request created](docs/images/import-result.png)

## Layout

```
a4h/                      top folder (system ID)
└── zmono_demo_<name>/    one folder per package (component)
    └── src/              abapGit serialized objects
```

Each folder under `a4h/` is the starting folder of its own abapGit repository on the SAP system.

The eleven abapGit repositories on the SAP system, all on the same remote and branch, labeled `monorepo`:

![abapGit repository list with the eleven ZMONO_DEMO components](docs/images/abapgit-repositories.png)

## Components

| Package               | Path                     | Content                              |
|-----------------------|--------------------------|--------------------------------------|
| `$ZMONO_DEMO_CORE`    | `a4h/zmono_demo_core`    | Shared logging core                  |
| `$ZMONO_DEMO_CALC`    | `a4h/zmono_demo_calc`    | Calculator with exceptions           |
| `$ZMONO_DEMO_TEXT`    | `a4h/zmono_demo_text`    | Text utilities                       |
| `$ZMONO_DEMO_SHAPES`  | `a4h/zmono_demo_shapes`  | Shapes via polymorphism              |
| `$ZMONO_DEMO_ORDER`   | `a4h/zmono_demo_order`   | Orders with discount strategies      |
| `$ZMONO_DEMO_MASTER`  | `a4h/zmono_demo_master`  | Product and stock master data        |
| `$ZMONO_DEMO_BILLING` | `a4h/zmono_demo_billing` | Invoicing                            |
| `$ZMONO_DEMO_STOCK`   | `a4h/zmono_demo_stock`   | Stock and reservations               |
| `$ZMONO_DEMO_PRICING` | `a4h/zmono_demo_pricing` | Price calculation                    |
| `$ZMONO_DEMO_UTILS`   | `a4h/zmono_demo_utils`   | Shared helpers                       |
| `$ZMONO_DEMO_LEGACY`  | `a4h/zmono_demo_legacy`  | Procedural customer/booking reports  |

## Intentional code smells

The code is demo material for static analysis with [abaplint.app](https://abaplint.app). It mixes clean and deliberately poor code, so the metrics show a contrast:

- **Clean, with unit tests:** CORE, CALC, TEXT, SHAPES, ORDER, MASTER
- **Deliberately poor, no tests:** PRICING (god class with long, complex methods), UTILS (hub class the poor packages depend on), BILLING ↔ STOCK (package cycle), LEGACY (procedural reports and obsolete statements)

`abaplint.json` is the abaplint default configuration (all rules enabled) with two changes: `files` points to `/a4h/**/*.*`, because the default only scans `/src/`, and `targetRules` defines planned values, see [docs/abaplint-targets.md](docs/abaplint-targets.md). Insights for the default branch: [abaplint.app/stats/MagPasulke/abap-monorepo-demo](https://abaplint.app/stats/MagPasulke/abap-monorepo-demo).
