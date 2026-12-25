#!/usr/bin/env bash
# Extra checks for empty values and absent keys.
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIMPLE_PROMPT_AUTO_APPLY=0
# shellcheck source=/dev/null
. "$ROOT/prompt.sh"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

cat > "$tmpdir/empty.toml" <<'TOML'
[prompt]
separator = ""
TOML

value="$(prompt_config_value separator '::' "$tmpdir/empty.toml")"
if [ "$value" = "" ]; then
  printf 'ok - keeps empty config value\n'
else
  printf 'not ok - keeps empty config value\n'
  exit 1
fi

value="$(prompt_config_value accent cyan "$tmpdir/empty.toml")"
if [ "$value" = "cyan" ]; then
  printf 'ok - falls back for absent key\n'
else
  printf 'not ok - falls back for absent key\n'
  exit 1
fi
