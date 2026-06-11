#!/usr/bin/env bash

# Shared helpers for cache-prune. Sourced by the entry point and tests.

json_scalar() {
  local file="$1"
  local key="$2"
  local line
  while IFS= read -r line; do
    case "$line" in
      *"$key"*:*)
        echo "$line" | cut -d ':' -f 2- | tr -d '"' | tr -d ' ' | tr -d ','
        return 0
        ;;
    esac
  done < "$file"
  return 1
}

json_string_array() {
  local file="$1"
  local key="$2"
  local line
  local in_array=0
  local pending=0
  while IFS= read -r line; do
    case "$line" in
      *"$key"*)
        pending=1
        case "$line" in
          *"["*) in_array=1; pending=0 ;;
        esac
        ;;
      *"["*)
        if [ "$pending" -eq 1 ]; then
          in_array=1
          pending=0
        fi
        ;;
      *"]"*)
        if [ "$in_array" -eq 1 ]; then
          break
        fi
        ;;
      *)
        if [ "$in_array" -eq 1 ]; then
          echo "$line" | cut -d '"' -f 2
        fi
        ;;
    esac
  done < "$file"
}

expand_path() {
  local path="$1"
  case "$path" in
    "~") echo "$HOME" ;;
    "~/"*) echo "$HOME/${path:2}" ;;
    *) echo "$path" ;;
  esac
}

human_bytes() {
  local bytes="$1"
  awk -v b="$bytes" 'BEGIN {
    split("B KiB MiB GiB TiB", units, " ")
    i = 1
    while (b >= 1024 && i < 5) {
      b = b / 1024
      i++
    }
    printf "%.1f %s", b, units[i]
    print ""
  }'
}

load_config() {
  local config="$1"
  CONFIG_MIN_AGE_DAYS="$(json_scalar "$config" min_age_days)"
  CONFIG_DRY_RUN="$(json_scalar "$config" dry_run)"
  mapfile -t CONFIG_ROOTS < <(json_string_array "$config" roots)
  mapfile -t CONFIG_EXCLUDES < <(json_string_array "$config" exclude)
}
