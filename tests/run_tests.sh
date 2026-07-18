#!/usr/bin/env bash
# Tests for prompt helpers and config loading.
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIMPLE_PROMPT_AUTO_APPLY=0
# shellcheck source=/dev/null
. "$ROOT/prompt.sh"

failures=0

fail() {
  printf 'not ok - %s\n' "$1"
  failures=$((failures + 1))
}

pass() {
  printf 'ok - %s\n' "$1"
}

assert_eq() {
  local actual="$1"
  local expected="$2"
  local label="$3"
  if [ "$actual" = "$expected" ]; then
    pass "$label"
  else
    fail "$label (expected '$expected', got '$actual')"
  fi
}

assert_match() {
  local actual="$1"
  local pattern="$2"
  local label="$3"
  if [[ "$actual" =~ $pattern ]]; then
    pass "$label"
  else
    fail "$label (got '$actual')"
  fi
}

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

cat > "$tmpdir/config.toml" <<'TOML'
[prompt]
time_format = "12h"
show_git = false
separator = " | "
accent = "green"
TOML

assert_eq "$(prompt_config_value time_format 24h "$tmpdir/config.toml")" "12h" "reads time format"
assert_eq "$(prompt_config_value show_git true "$tmpdir/config.toml")" "false" "reads show git flag"
assert_eq "$(prompt_config_value separator '::' "$tmpdir/config.toml")" " | " "reads separator"
assert_eq "$(prompt_config_value accent cyan "$tmpdir/config.toml")" "green" "reads accent"
assert_eq "$(prompt_config_value missing fallback "$tmpdir/config.toml")" "fallback" "uses fallback for missing key"
assert_eq "$(prompt_config_value time_format 24h "$tmpdir/missing.toml")" "24h" "uses fallback for missing file"

assert_match "$(prompt_time 24h)" '^[0-9]{2}:[0-9]{2}:[0-9]{2}$' "formats 24h time"
assert_match "$(prompt_time 12h)" '^[0-9]{2}:[0-9]{2}:[0-9]{2} [AP]M$' "formats 12h time"

home_saved="${HOME:-}"
HOME="$tmpdir"
assert_eq "$(prompt_short_dir "$tmpdir")" "~" "shortens home"
assert_eq "$(prompt_short_dir "$tmpdir/work")" "~/work" "shortens home child"
HOME="$home_saved"
assert_eq "$(prompt_short_dir "/opt/tools")" "/opt/tools" "keeps absolute path"

rendered="$(prompt_build)"
if [[ "$rendered" == *$'\n$ '* ]]; then
  pass "renders two prompt lines"
else
  fail "renders two prompt lines"
fi

python3 - "$ROOT/config.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)

prompt = data["prompt"]
assert prompt["time_format"] in {"12h", "24h"}
assert isinstance(prompt["show_git"], bool)
assert isinstance(prompt["separator"], str)
assert isinstance(prompt["accent"], str)
PY
if [ "$?" -eq 0 ]; then
  pass "parses config.toml"
else
  fail "parses config.toml"
fi

if bash -n "$ROOT/prompt.sh" "$ROOT/.bashrc" "$ROOT/tests/run_tests.sh"; then
  pass "shell syntax"
else
  fail "shell syntax"
fi

if [ "$failures" -eq 0 ]; then
  printf 'all tests passed\n'
  exit 0
fi

printf '%s test(s) failed\n' "$failures"
exit 1
