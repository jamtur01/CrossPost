#!/usr/bin/env python3
"""Reject Swift clone groups that exceed the recorded PMD baseline."""

import argparse
import hashlib
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

BASELINE = Path(__file__).with_name("swift-duplication-baseline.json")


def fingerprint(group: ET.Element) -> str:
    """Hash the reported clone without its file location or boundary-line context."""
    first = group.find("{*}file")
    fragment = group.findtext("{*}codefragment", default="")
    if first is None or not fragment:
        raise ValueError("PMD reported a clone without a file or code")
    lines = fragment.splitlines()
    lines[-1] = lines[-1][: int(first.attrib["endcolumn"]) - 1]
    lines[0] = lines[0][int(first.attrib["column"]) - 1 :]
    return hashlib.sha256("\n".join(lines).encode()).hexdigest()


def clones(report_path: Path) -> dict[str, list[str]]:
    """Read the clone fingerprints and locations from a successful PMD scan."""
    report = ET.parse(report_path).getroot()
    if not report.findall("{*}file") or report.findall("{*}error"):
        raise ValueError(f"PMD did not complete a valid scan in {report_path}")
    groups: dict[str, list[str]] = {}
    for group in report.findall("{*}duplication"):
        locations = groups.setdefault(fingerprint(group), [])
        for match in group.findall("{*}file"):
            path = match.attrib["path"]
            line = match.attrib["line"]
            locations.append(f"{path}:{line} ({group.attrib['tokens']} tokens)")
    return groups


def report_regressions(scope: str, groups: dict[str, list[str]], baseline: dict[str, int]) -> int:
    """Print clone groups with more occurrences than the baseline and return their count."""
    failures = 0
    for key, locations in groups.items():
        allowed = baseline.get(key, 0)
        if len(locations) > allowed:
            failures += 1
            print(f"{scope}: {len(locations)} copies, baseline has {allowed}", file=sys.stderr)
            for location in locations:
                print(f"  {location}", file=sys.stderr)
    return failures


def main() -> int:
    """Compare both scan scopes with the baseline, or print an updated baseline."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sources", type=Path)
    parser.add_argument("tests", type=Path)
    parser.add_argument("--print-baseline", action="store_true")
    args = parser.parse_args()
    try:
        observed = {"sources": clones(args.sources), "tests": clones(args.tests)}
        if args.print_baseline:
            counts = {
                scope: {key: len(locations) for key, locations in groups.items()}
                for scope, groups in observed.items()
            }
            print(json.dumps(counts, indent=2, sort_keys=True))
            return 0
        baseline: dict[str, dict[str, int]] = json.loads(BASELINE.read_text(encoding="utf-8"))
        failures = sum(
            report_regressions(scope, groups, baseline[scope]) for scope, groups in observed.items()
        )
    except (OSError, ET.ParseError, ValueError, KeyError) as error:
        print(f"Swift duplication check failed: {error}", file=sys.stderr)
        return 1
    if failures:
        return 1
    print("No new or expanded Swift clone groups")
    return 0


if __name__ == "__main__":
    sys.exit(main())
