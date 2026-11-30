#!/usr/bin/env python3
"""Find or create an exact requested simulator on an ephemeral Actions runner.

Never runs device creation locally; never deletes, erases or substitutes devices.
Outputs availability plus the exact device/runtime selected for the QA record.
"""
import json
import os
import subprocess
import sys


def read_list(kind):
    return json.loads(subprocess.check_output(["xcrun", "simctl", "list", kind, "--json"], text=True))[kind]


def select(name, devices, types, runtimes):
    ios = sorted([r for r in runtimes if ".iOS-" in r["identifier"] and r.get("isAvailable")],
                 key=lambda r: tuple(int(x) for x in r["version"].split(".")), reverse=True)
    for runtime in ios:
        for device in devices.get(runtime["identifier"], []):
            if device["name"] == name and device.get("isAvailable"):
                return {"available": True, "device_id": device["udid"], "device": name,
                        "runtime": runtime["identifier"], "os_version": runtime["version"], "created": False}
    device_type = next((d for d in types if d["name"] == name), None)
    if not device_type or not ios:
        return {"available": False, "device": name, "reason": "Exact device type or available iOS runtime is missing"}
    return {"available": False, "device": name, "type_id": device_type["identifier"], "runtimes": ios}


def main():
    name = sys.argv[1]
    result = select(name, read_list("devices"), read_list("devicetypes"), read_list("runtimes"))
    if result.get("type_id"):
        if os.environ.get("GITHUB_ACTIONS") != "true":
            sys.exit("Simulator creation is restricted to ephemeral GitHub Actions runners.")
        errors = []
        for runtime in result["runtimes"]:
            created = subprocess.run(["xcrun", "simctl", "create", name, result["type_id"], runtime["identifier"]], text=True, capture_output=True)
            if created.returncode == 0:
                result = {"available": True, "device": name, "device_id": created.stdout.strip(),
                          "runtime": runtime["identifier"], "os_version": runtime["version"], "created": True}
                break
            errors.append(created.stderr.strip())
        else:
            result = {"available": False, "device": name, "reason": "Exact device could not be created on installed runtimes", "errors": errors}
    print(json.dumps(result))


if __name__ == "__main__":
    main()
