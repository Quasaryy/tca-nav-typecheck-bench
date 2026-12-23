Swift 6.4.4, solver memory limit 512 MB, TCA 1.26.2, swift-navigation 2.11.2, iOS 17 deployment target, iOS Simulator.

### 6 destinations, side by side

| scope | modifier | stock: scopes | stock: solver peak | stock: body | patched: scopes | patched: solver peak | patched: body |
|---|---|---:|---:|---:|---:|---:|---:|
| deprecated `scope(state:action:)`, inline | `navigationDestination(item:)` | 611,114 | 404.8 MB (79.1%) | 9,710 ms | 606,215 | 402.1 MB (78.5%) | 9,966 ms |
| deprecated `scope(state:action:)`, inline | `destination(item:) wrapper` | 606,203 | 402.1 MB (78.5%) | 9,966 ms | 606,203 | 402.1 MB (78.5%) | 9,893 ms |
| enum scope, inline | `navigationDestination(item:)` | 7,871 | 4.2 MB (0.8%) | 182 ms | 383 | 0.3 MB (0.1%) | 76 ms |
| enum scope, inline | `destination(item:) wrapper` | 377 | 0.4 MB (0.1%) | 75 ms | 377 | 0.4 MB (0.1%) | 62 ms |
| enum scope through a typed property | `navigationDestination(item:)` | 7,786 | 4.1 MB (0.8%) | 155 ms | 298 | 0.2 MB (0.0%) | 47 ms |
| enum scope through a typed property | `destination(item:) wrapper` | 292 | 0.2 MB (0.1%) | 42 ms | 292 | 0.2 MB (0.1%) | 52 ms |

### Stock swift-navigation 2.11.2

Solver scopes per file (`Sema.NumConstraintScopes`); **error** = "unable to type-check this expression in reasonable time".

| scope | modifier | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | 12 | 14 |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| deprecated `scope(state:action:)`, inline | `navigationDestination(item:)` | 284 | 672 | 3,067 | 14,843 | 87,194 | 611,114 | **error** | **error** | **error** | **error** | **error** |
| deprecated `scope(state:action:)`, inline | `destination(item:) wrapper` | 239 | 521 | 2,668 | 13,884 | 84,995 | 606,203 | **error** | **error** | **error** | **error** | **error** |
| enum scope, inline | `navigationDestination(item:)` | 263 | 435 | 817 | 1,675 | 3,597 | 7,871 | 17,297 | 37,923 | 179,527 | **error** | **error** |
| enum scope, inline | `destination(item:) wrapper` | 212 | 245 | 278 | 311 | 344 | 377 | 410 | 443 | 509 | 575 | 641 |
| enum scope through a typed property | `navigationDestination(item:)` | 263 | 418 | 783 | 1,624 | 3,529 | 7,786 | 17,195 | 37,804 | 179,374 | **error** | **error** |
| enum scope through a typed property | `destination(item:) wrapper` | 212 | 228 | 244 | 260 | 276 | 292 | 308 | 324 | 356 | 388 | 420 |

### swift-navigation 2.11.2 with swift-navigation.patch

Solver scopes per file (`Sema.NumConstraintScopes`); **error** = "unable to type-check this expression in reasonable time".

| scope | modifier | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | 12 | 14 |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| deprecated `scope(state:action:)`, inline | `navigationDestination(item:)` | 241 | 525 | 2,674 | 13,892 | 85,005 | 606,215 | **error** | **error** | **error** | **error** | **error** |
| deprecated `scope(state:action:)`, inline | `destination(item:) wrapper` | 239 | 521 | 2,668 | 13,884 | 84,995 | 606,203 | **error** | **error** | **error** | **error** | **error** |
| enum scope, inline | `navigationDestination(item:)` | 213 | 247 | 281 | 315 | 349 | 383 | 417 | 451 | 519 | 587 | 655 |
| enum scope, inline | `destination(item:) wrapper` | 212 | 245 | 278 | 311 | 344 | 377 | 410 | 443 | 509 | 575 | 641 |
| enum scope through a typed property | `navigationDestination(item:)` | 213 | 230 | 247 | 264 | 281 | 298 | 315 | 332 | 366 | 400 | 434 |
| enum scope through a typed property | `destination(item:) wrapper` | 212 | 228 | 244 | 260 | 276 | 292 | 308 | 324 | 356 | 388 | 420 |
