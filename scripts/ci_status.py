#!/usr/bin/env python3
"""Write a small JSON status file that the assistant can read back from GitHub."""

import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

state = sys.argv[1] if len(sys.argv) > 1 else "unknown"
stage = sys.argv[2] if len(sys.argv) > 2 else ""
data = {
    "state": state,
    "stage": stage,
    "run_id": os.environ.get("GITHUB_RUN_ID", ""),
    "sha": os.environ.get("GITHUB_SHA", ""),
    "updated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
if len(sys.argv) > 3:
    data["extra"] = json.loads(sys.argv[3])

out = Path("ci/status.json")
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(out.read_text(encoding="utf-8"))