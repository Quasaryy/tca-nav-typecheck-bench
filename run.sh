#!/bin/bash
# Measures every variant twice: with swift-navigation 2.11.2 as is, and with swift-navigation.patch,
# which obsoletes its `navigationDestination(item:destination:)` polyfill where SwiftUI ships its own.
#
# usage: ./run.sh [simulator name]        (default: iPhone 18 Pro)
# needs: Xcode, python3, git, and typecheck-budget on PATH or in $TYPECHECK_BUDGET
set -euo pipefail
cd "$(dirname "$0")"

SIM="${1:-iPhone 18 Pro}"
DEST="platform=iOS Simulator,name=$SIM"
TB="${TYPECHECK_BUDGET:-$(command -v typecheck-budget || true)}"
if [ -z "$TB" ]; then
  echo "typecheck-budget not found: https://github.com/Quasaryy/swift-typecheck-budget" >&2
  exit 1
fi

python3 generate.py Sources/Bench

# The patched package: the same sources, swift-navigation overridden by a local, patched copy.
rm -rf Patched/Sources
mkdir -p Patched
cp -R Sources Patched/Sources
cp Package.resolved Patched/Package.resolved
sed 's#.package(url: "https://github.com/pointfreeco/swift-navigation", exact: "2.11.2")#.package(path: "swift-navigation")#' \
  Package.swift > Patched/Package.swift
if ! cmp -s swift-navigation.patch Patched/applied.patch; then
  rm -rf Patched/swift-navigation
  git clone --quiet --depth 1 --branch 2.11.2 https://github.com/pointfreeco/swift-navigation Patched/swift-navigation
  git -C Patched/swift-navigation apply ../../swift-navigation.patch
  cp swift-navigation.patch Patched/applied.patch
fi

# Failing variants are expected; keep compiling the other files after the first error.
KEEP_GOING=-IDEBuildingContinueBuildingAfterErrors=YES
"$TB" scan --top 100 --no-hints --work-dir .tcb-stock -- -scheme Bench -destination "$DEST" $KEEP_GOING \
  > stock.txt 2>&1 &
(cd Patched && "$TB" scan --top 100 --no-hints --work-dir .tcb -- -scheme Bench -destination "$DEST" $KEEP_GOING \
  > ../patched.txt 2>&1) &
wait

python3 summarize.py .tcb-stock/latest-scan.json Patched/.tcb/latest-scan.json | tee RESULTS.md
