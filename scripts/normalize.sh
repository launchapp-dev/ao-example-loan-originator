#!/usr/bin/env bash
# normalize.sh — Normalize loan application input into canonical JSON format
# Usage: scripts/normalize.sh data/applications/app-001.json
#
# Creates output/LOAN-YYYY-NNN/raw-application.json with normalized structure.

set -euo pipefail

INPUT_FILE="${1:-}"
if [[ -z "$INPUT_FILE" ]]; then
  echo "Usage: $0 <application-file.json>" >&2
  exit 1
fi

if [[ ! -f "$INPUT_FILE" ]]; then
  echo "Error: Input file not found: $INPUT_FILE" >&2
  exit 1
fi

# Extract application number from filename (e.g., app-001.json -> 001)
APP_NUM=$(basename "$INPUT_FILE" .json | sed 's/app-//')

# Generate loan ID: LOAN-YYYY-NNN
YEAR=$(date +%Y)
LOAN_ID="LOAN-${YEAR}-${APP_NUM}"
OUTPUT_DIR="output/${LOAN_ID}"

mkdir -p "$OUTPUT_DIR"

# Normalize: wrap application data with metadata envelope
python3 - <<PYEOF
import json
import sys
from datetime import datetime, timezone

with open("$INPUT_FILE") as f:
    raw = json.load(f)

normalized = {
    "loan_id": "$LOAN_ID",
    "application_number": "$APP_NUM",
    "received_at": datetime.now(timezone.utc).isoformat(),
    "source_file": "$INPUT_FILE",
    "schema_version": "1.0",
    "application": raw
}

with open("$OUTPUT_DIR/raw-application.json", "w") as f:
    json.dump(normalized, f, indent=2)

status = {
    "loan_id": "$LOAN_ID",
    "output_dir": "$OUTPUT_DIR",
    "status": "normalized",
    "normalized_at": datetime.now(timezone.utc).isoformat(),
    "source_file": "$INPUT_FILE"
}

with open("$OUTPUT_DIR/normalize-status.json", "w") as f:
    json.dump(status, f, indent=2)

print(f"Normalized application to {normalized['loan_id']}")
print(f"Output directory: $OUTPUT_DIR")
PYEOF
