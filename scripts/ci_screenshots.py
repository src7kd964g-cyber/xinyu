#!/usr/bin/env python3
"""Run the built app in an iOS Simulator and capture one screenshot per page."""

import json
import subprocess
import sys
import time
from pathlib import Path

BUNDLE_ID = "com.xinyu.coupleplay"

# (demoScreen launch argument, output file stem, seconds to wait after launch)
SCREENS = [
    ("home", "01_home", 3.2),
    ("setup_truth", "02_setup_truth", 3.0),
    ("truth_basic", "03_truth_basic", 3.2),
    ("truth_medium", "04_truth_medium", 3.2),
    ("truth_adult", "05_truth_adult", 3.2),
    ("dare_medium", "06_dare_medium", 3.2),
    ("board", "07_board", 3.4),
    ("board_preview", "08_board_preview", 4.8),
    ("board_task", "09_board_task", 4.8),
    ("board_adult", "10_board_adult", 4.8),
    ("adult_gate", "11_adult_gate", 3.2),
    ("winner", "12_winner", 5.2),
    ("settings", "13_settings", 3.4),
    ("setup_board", "14_setup_board", 3.0),
]


def simctl_json(*args):
    output = subprocess.check_output(["xcrun", "simctl", *args], text=True)
    return json.loads(output)


def choose_device():
    devices = simctl_json("list", "-j", "devices", "available").get("devices", {})
    candidates = []
    for runtime, items in devices.items():
        if "iOS" not in runtime:
            continue
        for device in items:
            name = device.get("name", "")
            if "iPhone" not in name or not device.get("isAvailable", True):
                continue
            score = 1 if ("Pro" in name and "Max" not in name) else 0
            candidates.append((score, runtime, name, device["udid"]))
    if candidates:
        candidates.sort(reverse=True)
        _, runtime, name, udid = candidates[0]
        print(f"Using simulator: {name} ({runtime}) {udid}")
        return udid

    # Fallback: create a fresh iPhone simulator from an installed iOS runtime.
    runtimes = simctl_json("list", "-j", "runtimes", "available").get("runtimes", [])
    ios_runtimes = [r for r in runtimes if r.get("platform") == "iOS" and r.get("isAvailable", True)]
    device_types = simctl_json("list", "-j", "devicetypes").get("devicetypes", [])
    iphone_types = [d for d in device_types if "iPhone" in d.get("name", "") and "SE" not in d.get("name", "")]
    if not ios_runtimes or not iphone_types:
        raise SystemExit("No available iOS Simulator runtime/device type found.")
    runtime = sorted(ios_runtimes, key=lambda r: r.get("version", ""))[-1]
    device_type = sorted(iphone_types, key=lambda d: d.get("name", ""))[-1]
    udid = subprocess.check_output(
        ["xcrun", "simctl", "create", "Xinyu CI iPhone", device_type["identifier"], runtime["identifier"]],
        text=True,
    ).strip()
    print(f"Created simulator: {device_type['name']} ({runtime['name']}) {udid}")
    return udid


def run_optional(cmd):
    result = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if result.returncode != 0:
        print(f"(optional) {' '.join(cmd)} -> {result.stdout.strip()}")
    return result.returncode


def main():
    if len(sys.argv) < 3:
        raise SystemExit("Usage: ci_screenshots.py <path-to-Xinyu.app> <output-dir>")

    app_path = Path(sys.argv[1]).resolve()
    out_dir = Path(sys.argv[2]).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    if not app_path.is_dir():
        raise SystemExit(f"App bundle not found: {app_path}")

    udid = choose_device()

    print("Booting simulator…")
    subprocess.run(["xcrun", "simctl", "boot", udid], stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
    subprocess.run(["xcrun", "simctl", "bootstatus", udid, "-b"], check=True, timeout=420)

    # Cosmetic: clean status bar and dark appearance.
    run_optional(
        [
            "xcrun", "simctl", "status_bar", udid, "override",
            "--time", "9:41",
            "--batteryState", "charged",
            "--batteryLevel", "100",
            "--wifiBars", "3",
            "--cellularBars", "4",
        ]
    )
    run_optional(["xcrun", "simctl", "ui", udid, "appearance", "dark"])

    print(f"Installing {app_path}…")
    subprocess.run(["xcrun", "simctl", "install", udid, str(app_path)], check=True)

    for screen, stem, wait_seconds in SCREENS:
        subprocess.run(
            ["xcrun", "simctl", "terminate", udid, BUNDLE_ID],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        time.sleep(0.4)

        launch = subprocess.run(
            ["xcrun", "simctl", "launch", udid, BUNDLE_ID, "-demoScreen", screen],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        print(f"[{stem}] launch({screen}) -> {launch.stdout.strip()}")
        if launch.returncode != 0:
            raise SystemExit(f"Failed to launch screen {screen}: {launch.stdout}")

        time.sleep(wait_seconds)

        png_path = out_dir / f"{stem}.png"
        subprocess.run(
            ["xcrun", "simctl", "io", udid, "screenshot", "--type=png", str(png_path)],
            check=True,
        )
        if not png_path.exists() or png_path.stat().st_size < 20_000:
            raise SystemExit(f"Screenshot missing or suspiciously small: {png_path}")
        print(f"[{stem}] saved {png_path.name} ({png_path.stat().st_size} bytes)")

    print("All screenshots captured.")


if __name__ == "__main__":
    main()