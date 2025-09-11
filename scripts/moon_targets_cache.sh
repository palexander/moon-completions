#!/bin/bash
set -euo pipefail
ROOT=${1:-}
if [[ -z "$ROOT" ]]; then
  ROOT="$PWD"
fi

. "$(dirname "$0")/../lib/root_detect.sh" 2>/dev/null || true
. "$(dirname "$0")/../lib/cache_path.sh" 2>/dev/null || true

if command -v moon_detect_root >/dev/null 2>&1; then
  ROOT=$(moon_detect_root "$ROOT" || echo "$ROOT")
fi

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
OUT_FILE="${MOON_COMPLETIONS_CACHE:-$(moon_completions_cache_path "$ROOT" 2>/dev/null || echo "$CACHE_DIR/moon_targets.txt")}"
TMP_FILE="$OUT_FILE.tmp$$"

mkdir -p "$CACHE_DIR"
command -v moon >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0

(
  # Run queries from the workspace root
  cd "$ROOT" 2>/dev/null || exit 0

  # Single query approach - get all data at once
  moon_data=$(moon query tasks --json 2>/dev/null) || exit 1
  
  {
    # Project:task format
    printf '%s' "$moon_data" | jq -r '.tasks | to_entries[] | .key as $p | (.value | keys[] | "\($p):\(.)")'
    
    # Bare project IDs  
    printf '%s' "$moon_data" | jq -r '.tasks | keys[]'
    
    # Unique :task format
    printf '%s' "$moon_data" | jq -r '.tasks | [to_entries[].value | keys[]] | unique[] | ":\(.)"'
  } 2>/dev/null
) | awk 'length>0 {print}' | sort -u > "$TMP_FILE" || true

mv "$TMP_FILE" "$OUT_FILE" 2>/dev/null || cp "$TMP_FILE" "$OUT_FILE"
