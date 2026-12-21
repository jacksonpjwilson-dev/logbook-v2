#!/usr/bin/env python3
"""Package native QA evidence into portable, lossless review bundles.

Keep every screenshot, manifest, diagnostic and failed-test recording. Omit only
passed-test recordings, whose individual screenshots remain in the inventory.
"""
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys


def package(root, latest=False, bundle_limit=400 * 1024 * 1024):
    destination = root / "review-bundles"
    if destination.exists():
        shutil.rmtree(destination)  # This script owns only its generated output.
    inventory = {"retained": [], "omitted_passed_recordings": []}

    def retain(source, group, relative):
        target = destination / group / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        try:
            os.link(source, target)
        except OSError:
            shutil.copy2(source, target)
        return str(target.relative_to(destination / group))

    runs = sorted(p for p in root.glob("daily-home-*") if p.is_dir())
    if latest: runs = runs[-1:]
    inventory["runs_packaged"] = [p.name for p in runs]
    for run in runs:
        if not run.is_dir():
            continue
        summary_path = run / "summary.json"
        summary = json.loads(summary_path.read_text()) if summary_path.exists() else {}
        failed = {item["testIdentifierString"] for item in summary.get("testFailures", [])}
        for filename in ["summary.json", "xcodebuild.log"]:
            source = run / filename
            if source.is_file():
                retain(source, "summary", Path(run.name) / filename)
        manifest_path = run / "screenshots/manifest.json"
        if not manifest_path.exists():
            continue
        retain(manifest_path, "summary", Path(run.name) / "manifest.json")
        for case in json.loads(manifest_path.read_text()):
            identifier = case["testIdentifier"]
            for attachment in case["attachments"]:
                name = attachment["exportedFileName"]
                if Path(name).name != name:
                    raise ValueError("Attachment path must be a filename")
                source = run / "screenshots" / name
                if not source.is_file() or source.is_symlink():
                    continue
                title = attachment.get("suggestedHumanReadableName", "")
                if source.suffix.lower() in [".mp4", ".mov"] and identifier not in failed:
                    inventory["omitted_passed_recordings"].append({"test": identifier, "name": title})
                    continue
                group = "flows"
                if source.suffix.lower() in [".png", ".jpg", ".jpeg"]:
                    if title.startswith("Library-empty-"):
                        group = "library-empty"
                    elif title.startswith("Library-populated-"):
                        group = "library-populated"
                    elif "testEveryThemeKeepsSharedDailyWidgets" in identifier:
                        group = "themes-empty" if "-empty-" in title else "themes-populated"
                relative = retain(source, group, Path(run.name) / name)
                inventory["retained"].append({"test": identifier, "name": title, "group": group, "file": relative, "bytes": source.stat().st_size})
    # Keep all failure evidence, splitting raw bytes losslessly when a recording
    # or a whole flow bundle exceeds the connector's download budget.
    limit = bundle_limit
    # Native-resolution theme/library captures can outgrow a single upload too.
    # Keep the category in the inventory and send overflow through the existing
    # lossless flow buckets; never drop screenshots or enlarge the transport cap.
    category_bytes = {}
    for item in inventory["retained"]:
        group = item["group"]
        if group == "flows":
            continue
        used = category_bytes.get(group, 0)
        if used + item["bytes"] <= limit:
            category_bytes[group] = used + item["bytes"]
            continue
        source = destination / group / item["file"]
        target = destination / "flows" / item["file"]
        target.parent.mkdir(parents=True, exist_ok=True)
        source.rename(target)
        item["original_group"] = group
        item["group"] = "flows"
    bucket, used = 1, 0
    for item in inventory["retained"]:
        if item["group"] != "flows":
            continue
        source = destination / "flows" / item["file"]
        size = source.stat().st_size
        pieces = []
        digest = hashlib.sha256()
        with source.open("rb") as stream:
            part = 0
            while True:
                data = stream.read(limit)
                if not data:
                    break
                digest.update(data)
                if used + len(data) > limit:
                    bucket, used = bucket + 1, 0
                if bucket > 6:
                    raise ValueError("Flow evidence needs more than six lossless upload bundles")
                group = f"flows-{bucket}"
                relative = item["file"] + (f".part-{part:03d}" if size > limit else "")
                target = destination / group / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
                pieces.append({"group": group, "file": relative, "bytes": len(data)})
                used += len(data)
                part += 1
        item["chunks"] = pieces
        item["sha256"] = digest.hexdigest()
        # Only remove this script's generated hard link, never the raw attachment.
        source.unlink()
    if (destination / "flows").exists():
        shutil.rmtree(destination / "flows")
    inventory["flow_reassembly"] = "Concatenate each retained item's chunks in listed order; verify bytes and sha256. Original exported filenames and manifests remain unchanged."
    for source in sorted(root.glob("runner-device-*/device.json")) + sorted(root.glob("device-unavailable-*/README.md")):
        retain(source, "summary", Path(source.parent.name) / source.name)
    report = root.parent / "REPORT.md"
    if report.exists():
        retain(report, "summary", Path("REPORT.md"))
    summary_dir = destination / "summary"
    summary_dir.mkdir(parents=True, exist_ok=True)
    (summary_dir / "inventory.json").write_text(json.dumps(inventory, indent=2) + "\n")
    sizes = {group.name: sum(p.stat().st_size for p in group.rglob("*") if p.is_file()) for group in destination.iterdir() if group.is_dir()}
    print(json.dumps({"files_retained": len(inventory["retained"]), "group_bytes": sizes}))
    if any(size > 450 * 1024 * 1024 for size in sizes.values()):
        raise ValueError("Review bundle exceeds the 450 MiB transport budget; preserve and split it further")


if __name__ == "__main__":
    package(Path(sys.argv[1]), latest="--latest" in sys.argv[2:])
