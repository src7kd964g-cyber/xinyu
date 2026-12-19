#!/usr/bin/env python3
"""Decode the base64-stored PNG sources before an Xcode build on macOS."""

import base64
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "Xinyu" / "Assets.xcassets"
REPO_ASSETS = ROOT / "repo_assets"

TARGETS = {
    "icon_1024": ASSETS / "AppIcon.appiconset" / "Icon-1024.png",
    "hero_hearts_3x": ASSETS / "HeroHearts.imageset" / "hero_hearts@3x.png",
    "app_mark_3x": ASSETS / "AppMark.imageset" / "app_mark@3x.png",
}

for name, destination in TARGETS.items():
    parts = sorted(REPO_ASSETS.glob(f"{name}.part*.b64"))
    single = REPO_ASSETS / f"{name}.b64"
    if not parts and single.exists():
        parts = [single]

    if not parts:
        if destination.exists():
            print(f"keep existing {destination.relative_to(ROOT)}")
            continue
        raise SystemExit(f"missing base64 source for {name}")

    payload = "".join(part.read_text(encoding="ascii").strip() for part in parts)
    data = base64.b64decode(payload)
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(data)
    print(f"decoded {destination.relative_to(ROOT)} ({len(data)} bytes)")