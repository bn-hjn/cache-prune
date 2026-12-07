#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

fail() {
  echo "test failed: $1" >&2
  exit 1
}

mkdir -p "$TMP_DIR/cache/pip" "$TMP_DIR/cache/hf"

old="$TMP_DIR/cache/pip/old.whl"
new="$TMP_DIR/cache/pip/new.whl"
lock="$TMP_DIR/cache/pip/session.lock"

echo old > "$old"
echo new > "$new"
echo lock > "$lock"

touch -t 202001010000 "$old" "$lock"

cat > "$TMP_DIR/config.json" <<JSON
{
  "min_age_days": 30,
  "dry_run": true,
  "roots": [
    "$TMP_DIR/cache/pip"
  ],
  "exclude": [
    "*.lock"
  ]
}
JSON

dry_output="$("$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/config.json")"
case "$dry_output" in
  *"would remove $old"*) ;;
  *) fail "dry-run did not report the old file" ;;
esac

[ -f "$old" ] || fail "dry-run deleted the old file"
[ -f "$lock" ] || fail "dry-run deleted the excluded file"

apply_output="$("$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/config.json" --apply)"
case "$apply_output" in
  *"removed $old"*) ;;
  *) fail "apply did not report the old file" ;;
esac

[ ! -e "$old" ] || fail "apply did not remove the old file"
[ -f "$new" ] || fail "apply removed a fresh file"
[ -f "$lock" ] || fail "apply removed an excluded file"
[ -d "$TMP_DIR/cache/pip" ] || fail "apply removed the cache root"

echo "cache-prune tests passed"
