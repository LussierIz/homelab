#!/usr/bin/env bash
set -euo pipefail

: "${NTFY_URL:=https://ntfy.sh}"
: "${NTFY_TOPIC:=<NTFY_TOPIC>}"

TITLE="${1:-homelab}"
MESSAGE="${2:-notification}"

if [[ "${NTFY_TOPIC}" == "<NTFY_TOPIC>" ]]; then
  echo "Set NTFY_TOPIC via environment or EnvironmentFile before sending." >&2
  exit 1
fi

curl -fsS \
  -H "Title: ${TITLE}" \
  -d "${MESSAGE}" \
  "${NTFY_URL%/}/${NTFY_TOPIC}"