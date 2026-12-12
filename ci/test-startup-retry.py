#!/usr/bin/env python3
"""Allow one CI-device fallback only for a proven pre-XCTest destination failure."""
from pathlib import Path
import re
import sys


def destination_unavailable_before_tests(exit_code, log):
    if exit_code in (0, 65):  # Never replay a successful run, build failure or assertion failure.
        return False
    unavailable = "Unable to find a device matching the provided destination specifier:" in log
    started = re.search(r"Test (?:Suite|Case) .+ started", log) is not None
    return unavailable and not started


if __name__ == "__main__":
    artifacts = Path(__file__).resolve().parents[1] / "native-ios/QA/artifacts"
    logs = list(artifacts.glob("daily-home-*/xcodebuild.log"))
    latest = max(logs, key=lambda p: p.stat().st_mtime) if logs else None
    retry = latest is not None and destination_unavailable_before_tests(int(sys.argv[1]), latest.read_text())
    if retry:
        print("Confirmed destination discovery failure before any XCTest case started; completed results will not be replayed.")
    sys.exit(0 if retry else 1)
