#!/usr/bin/env bash
set -euo pipefail

python3 - "${1:-http://127.0.0.1:8500}" <<'PY'
import json
import sys
from urllib.request import ProxyHandler, build_opener

base_url = sys.argv[1].rstrip("/")
opener = build_opener(ProxyHandler({}))

with opener.open(f"{base_url}/health", timeout=5) as response:
    if response.status != 200 or json.load(response) != {"status": "ok"}:
        raise SystemExit("Unexpected /health response")

with opener.open(f"{base_url}/info", timeout=5) as response:
    info = json.load(response)
    if response.status != 200 or info != {"service": "linux-docker-nginx-lab", "uid": 10001}:
        raise SystemExit(f"Unexpected /info response: {info}")

print("OK: /health and /info are reachable through Nginx. The API runs with UID 10001.")
PY
