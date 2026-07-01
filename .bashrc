# shellcheck shell=bash
# Source the prompt from a predictable location. Set
# SIMPLE_PROMPT_ROOT before sourcing to use a different checkout.

if [ -n "${BASH_VERSION:-}" ]; then
  SIMPLE_PROMPT_ROOT="${SIMPLE_PROMPT_ROOT:-$HOME/.config/simple-bash-prompt}"
  if [ -r "$SIMPLE_PROMPT_ROOT/prompt.sh" ]; then
    # shellcheck source=/dev/null
    . "$SIMPLE_PROMPT_ROOT/prompt.sh"
  fi
fi
