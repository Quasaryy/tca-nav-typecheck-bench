#!/usr/bin/env python3
"""Turns typecheck-budget reports of the stock and the patched package into Markdown tables.

usage: summarize.py STOCK_REPORT.json PATCHED_REPORT.json
"""

import json
import re
import sys
from pathlib import Path

from generate import COUNTS, MODIFIERS, SCOPES

NAME = re.compile(r"Variants/(?P<scope>\w+)-(?P<modifier>\w+)-(?P<n>\d+)\.swift$")


def load(path):
    report = json.loads(Path(path).read_text())
    cells = {}
    for f in report["files"]:
        m = NAME.search(f["path"])
        if m:
            body = next((x["ms"] for x in f["functions"] if x["name"].endswith("body.getter")), None)
            cells[(m["scope"], m["modifier"], int(m["n"]))] = {
                "scopes": f["scopes"], "mb": f["solver_bytes"] / 1048576, "pct": f["pct"], "body_ms": body,
            }
    failed = set()
    for e in report.get("errors", []):
        m = NAME.search(e["path"])
        if m:
            failed.add((m["scope"], m["modifier"], int(m["n"])))
    return report, cells, failed


def fmt(cell, failed):
    if failed:
        return "**error**"
    if cell is None:
        return "–"
    return f"{cell['scopes']:,}"


def table(title, cells, failed):
    lines = [f"### {title}", "", "Solver scopes per file (`Sema.NumConstraintScopes`); **error** = "
             "\"unable to type-check this expression in reasonable time\".", ""]
    lines.append("| scope | modifier | " + " | ".join(str(n) for n in COUNTS) + " |")
    lines.append("|---|---|" + "---:|" * len(COUNTS))
    for scope, scope_desc in SCOPES.items():
        for modifier, modifier_desc in MODIFIERS.items():
            row = [fmt(cells.get((scope, modifier, n)), (scope, modifier, n) in failed) for n in COUNTS]
            lines.append(f"| {scope_desc} | `{modifier_desc}` | " + " | ".join(row) + " |")
    return "\n".join(lines)


def at(n, stock, patched):
    (s_cells, s_failed), (d_cells, d_failed) = stock, patched
    lines = [f"### {n} destinations, side by side", "",
             "| scope | modifier | stock: scopes | stock: solver peak | stock: body | "
             "patched: scopes | patched: solver peak | patched: body |",
             "|---|---|---:|---:|---:|---:|---:|---:|"]

    def part(cell, failed):
        if failed:
            return ["**error**", "", ""]
        if cell is None:
            return ["–", "", ""]
        body = f"{cell['body_ms']:,.0f} ms" if cell["body_ms"] is not None else ""
        return [f"{cell['scopes']:,}", f"{cell['mb']:.1f} MB ({cell['pct']:.1f}%)", body]

    for scope, scope_desc in SCOPES.items():
        for modifier, modifier_desc in MODIFIERS.items():
            key = (scope, modifier, n)
            row = part(s_cells.get(key), key in s_failed) + part(d_cells.get(key), key in d_failed)
            lines.append(f"| {scope_desc} | `{modifier_desc}` | " + " | ".join(row) + " |")
    return "\n".join(lines)


def main():
    s_report, s_cells, s_failed = load(sys.argv[1])
    d_report, d_cells, d_failed = load(sys.argv[2])
    print(f"Swift {s_report['swift']}, solver memory limit {s_report['limit_mb']} MB, "
          f"TCA 1.26.2, swift-navigation 2.11.2, iOS 17 deployment target, iOS Simulator.\n")
    print(at(6, (s_cells, s_failed), (d_cells, d_failed)))
    print()
    print(table("Stock swift-navigation 2.11.2", s_cells, s_failed))
    print()
    print(table("swift-navigation 2.11.2 with swift-navigation.patch", d_cells, d_failed))


if __name__ == "__main__":
    main()
