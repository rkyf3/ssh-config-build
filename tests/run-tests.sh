#!/usr/bin/env bash
# Test harness for ssh-config-build. Uses throwaway configs under a temp dir.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
build="$root/bin/ssh-config-build"
work="$(mktemp -d "${TMPDIR:-/tmp}/scb-tests.XXXXXX")"
trap 'rm -rf "$work"' EXIT

pass=0
fail=0

run_case() {
  local label="$1"
  shift
  if "$@"; then
    pass=$((pass + 1))
    printf 'ok   %s\n' "$label"
  else
    fail=$((fail + 1))
    printf 'FAIL %s\n' "$label"
  fi
}

write_config() {
  cat >"$work/fragments.json" <<'JSON'
{
  "output": "build/ssh_config",
  "fragments": [
    {"name": "hosts", "order": 30, "enabled": true, "lines": ["Host db1", "    HostName db1.internal.test"]},
    {"name": "defaults", "order": 10, "enabled": true, "lines": ["Host *", "    ServerAliveInterval 60"]},
    {"name": "legacy", "order": 20, "enabled": false, "lines": ["Host old", "    HostName old.internal.test"]}
  ]
}
JSON
}

test_render_order() {
  "$build" --config "$work/fragments.json" --output "$work/out/ssh_config" >/dev/null
  local defaults hosts
  defaults="$(grep -n 'fragment defaults' "$work/out/ssh_config" | cut -d: -f1)"
  hosts="$(grep -n 'fragment hosts' "$work/out/ssh_config" | cut -d: -f1)"
  [ -n "$defaults" ] && [ -n "$hosts" ] && [ "$defaults" -lt "$hosts" ]
}

test_disabled_skipped() {
  grep -q 'disabled, skipped' "$work/out/ssh_config"
}

test_list_mode() {
  "$build" --list --config "$work/fragments.json" | grep -q 'defaults'
}

test_check_ok() {
  "$build" --check --config "$work/fragments.json" >/dev/null
}

test_duplicate_order_rejected() {
  cat >"$work/dup.json" <<'JSON'
{
  "output": "build/other",
  "fragments": [
    {"name": "a", "order": 10, "enabled": true, "lines": ["Host a"]},
    {"name": "b", "order": 10, "enabled": true, "lines": ["Host b"]}
  ]
}
JSON
  if "$build" --check --config "$work/dup.json" >/dev/null 2>&1; then
    return 1
  fi
  return 0
}

test_empty_fragments_rejected() {
  printf '{"output": "build/empty", "fragments": []}\n' >"$work/empty.json"
  if "$build" --check --config "$work/empty.json" >/dev/null 2>&1; then
    return 1
  fi
  return 0
}

test_help() {
  "$build" --help | grep -q 'usage:'
}

write_config
run_case 'render keeps order' test_render_order
run_case 'disabled fragment skipped' test_disabled_skipped
run_case 'list mode prints fragments' test_list_mode
run_case 'check accepts valid config' test_check_ok
run_case 'duplicate order rejected' test_duplicate_order_rejected
run_case 'empty fragment list rejected' test_empty_fragments_rejected
run_case 'help exits cleanly' test_help

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
