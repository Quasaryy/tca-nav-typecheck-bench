# TCA navigation chain type-checking benchmark

How much work the Swift constraint solver does for a chain of `navigationDestination(item:)`
modifiers in a TCA view, depending on:

- how the destination is scoped:
  - deprecated `$store.scope(state: \.destination?.x, action: \.destination.x)`, inline;
  - enum scope `$store.scope(\.destination, action: \.destination).x`, inline;
  - enum scope through a typed property, `destination.x`;
- which modifier is called: `navigationDestination(item:destination:)` or a wrapper with a unique
  name ([Wrapper.swift](Sources/Bench/Wrapper.swift));
- whether swift-navigation is patched ([swift-navigation.patch](swift-navigation.patch));
- the number of destinations, from 1 to 14.

Setup: Xcode 27.3 (Swift 6.4.4), TCA 1.26.2, swift-navigation 2.11.2, iOS 17 deployment target,
iOS Simulator, Debug, no package traits enabled.

## Results

The number is `Sema.NumConstraintScopes` for a file with one view. It is deterministic: the same
toolchain gives the same counts. "error" is "the compiler is unable to type-check this expression in
reasonable time". The full tables are in [RESULTS.md](RESULTS.md).

| `navigationDestination(item:)` | 6 | 8 | 10 | 12 | 14 |
|---|---:|---:|---:|---:|---:|
| deprecated scope | 611,114 | error | error | error | error |
| enum scope, inline | 7,871 | 37,923 | 179,527 | error | error |
| enum scope, typed property | 7,786 | 37,804 | 179,374 | error | error |
| enum scope, inline, patched swift-navigation | 383 | 451 | 519 | 587 | 655 |

- The deprecated scope is exponential on its own. Neither the wrapper nor the patch helps.
- With enum scope, the typed property makes no real difference.
- With enum scope, the remaining growth comes from two equally ranked `navigationDestination(item:)`
  overloads: SwiftUI's and swift-navigation's polyfill. The patch obsoletes the polyfill where
  SwiftUI ships its own modifier, and growth becomes linear, as with the wrapper.

The patch is [swift-navigation#386](https://github.com/pointfreeco/swift-navigation/pull/386), which
was merged after the 2.11.2 release. SwiftUI's modifier requires a `Hashable` item and the polyfill
doesn't, so on iOS 17+ targets the patch is source-breaking for non-`Hashable` items.
[IOS16Check](IOS16Check) checks that the polyfill still covers both kinds of items on an iOS 16
target.

## Running

You need Xcode, Python 3, git and
[typecheck-budget](https://github.com/Quasaryy/swift-typecheck-budget).

```bash
TYPECHECK_BUDGET=/path/to/typecheck-budget ./run.sh "iPhone 18 Pro"
```

`run.sh` generates the variants ([generate.py](generate.py)), builds the package with the original
and with the patched swift-navigation, and writes RESULTS.md. The first run also builds all
dependencies and takes a few minutes. Some variants are expected to fail.

The iOS 16 check uses the patched copy that `run.sh` creates:

```bash
cd IOS16Check && xcodebuild build -scheme IOS16Check -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -skipMacroValidation
```
