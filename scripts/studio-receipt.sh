#!/usr/bin/env bash
#
# studio-receipt.sh — Writes a valid stage receipt for Egyphs Entertainment.
#
# Usage: ./scripts/studio-receipt.sh <STAGE_NAME> <STATUS> [ARTIFACTS...]
#
# Example: ./scripts/studio-receipt.sh STAGE_2_AUDIT PASSED dist/index.html studio/receipts/
#
# Writes: studio/receipts/<STAGE_NAME>.json
#
set -euo pipefail

STAGE="${1:?ERROR: STAGE_NAME is required}"
STATUS="${2:?ERROR: STATUS is required (PASSED|FAILED|SKIPPED)}"
shift 2

RECEIPT_DIR="studio/receipts"
mkdir -p "$RECEIPT_DIR"

RECEIPT_FILE="$RECEIPT_DIR/${STAGE}.json"

ARTIFACTS_JSON="[]"
if [ "$#" -gt 0 ]; then
  # Build a JSON array of quoted artifact strings without depending on jq.
  FIRST=1
  PARTS="["
  for a in "$@"; do
    if [ "$FIRST" -eq 1 ]; then
      FIRST=0
    else
      PARTS="${PARTS},"
    fi
    # Escape backslashes and double-quotes for JSON string safety.
    ESCAPED=$(printf '%s' "$a" | sed 's/\\/\\\\/g; s/"/\\"/g')
    PARTS="${PARTS}\"${ESCAPED}\""
  done
  PARTS="${PARTS}]"
  ARTIFACTS_JSON="$PARTS"
fi

TIMESTAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
GIT_SHA="$(git rev-parse --short HEAD 2>/dev/null || echo 'unknown')"

cat > "$RECEIPT_FILE" <<JSON
{
  "studio": "Egyphs Entertainment",
  "product_slug": "egyphs-studio",
  "stage": "${STAGE}",
  "status": "${STATUS}",
  "timestamp": "${TIMESTAMP}",
  "git_sha": "${GIT_SHA}",
  "verified_at": "${TIMESTAMP}",
  "artifacts": ${ARTIFACTS_JSON}
}
JSON

echo "Receipt written: ${RECEIPT_FILE}"
