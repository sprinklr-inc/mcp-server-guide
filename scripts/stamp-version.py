#!/usr/bin/env python3
"""Set .version on a plugin manifest JSON file."""
import json
import sys
from pathlib import Path

if len(sys.argv) != 3:
    sys.exit("usage: stamp-version.py <version> <manifest.json>")

version, path = sys.argv[1], Path(sys.argv[2])
data = json.loads(path.read_text())
data["version"] = version
path.write_text(json.dumps(data, indent=2) + "\n")
