#!/usr/bin/env bash
set -euo pipefail
BASE_URL="${1:-http://localhost:5678/webhook/inbox-triage}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
for name in lead support spam; do
  echo; echo "=== $name ==="
  curl -sS -X POST "$BASE_URL" -H 'Content-Type: application/json' --data-binary "@$ROOT/sample-payloads/$name.json" || true
  echo
  sleep 1
done
