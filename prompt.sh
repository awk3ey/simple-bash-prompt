# shellcheck shell=bash
# Two-line Bash prompt with time, directory, and optional git branch.

if [ -z "${BASH_VERSION:-}" ]; then
  return 0 2>/dev/null || exit 0
fi

SIMPLE_PROMPT_CONFIG="${SIMPLE_PROMPT_CONFIG:-$HOME/.config/simple-bash-prompt/config.toml}"

prompt_config_value() {
  local key="$1"
  local fallback="$2"
  local file="${3:-$SIMPLE_PROMPT_CONFIG}"
  local section=""
  local line=""

  if [ ! -r "$file" ]; then
    printf '%s' "$fallback"
    return 0
  fi

  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      \#*|'') continue ;;
      \[*\])
        section="${line:1:${#line}-2}"
        continue
        ;;
    esac
    if [ "$section" = "prompt" ]; then
      case "$line" in
        "$key"[[:space:]]=*)
          line="${line#*=}"
          line="${line#"${line%%[![:space:]]*}"}"
          line="${line%"${line##*[![:space:]]}"}"
          line="${line#\"}"
          line="${line%\"}"
          printf '%s' "$line"
          return 0
          ;;
      esac
    fi
  done < "$file"

  printf '%s' "$fallback"
}

prompt_truthy() {
  case "${1:-}" in
    true|yes|on|1) return 0 ;;
    *) return 1 ;;
  esac
}

prompt_color() {
  case "${1:-cyan}" in
    black) printf '30' ;;
    red) printf '31' ;;
    green) printf '32' ;;
    yellow) printf '33' ;;
    blue) printf '34' ;;
    magenta) printf '35' ;;
    cyan) printf '36' ;;
    white) printf '37' ;;
    *) printf '36' ;;
  esac
}

prompt_color_code() {
  local code
  code="$(prompt_color "${1:-cyan}")"
  printf '\001\033[%sm\002' "$code"
}

prompt_reset_code() {
  printf '\001\033[0m\002'
}

prompt_dim_code() {
  printf '\001\033[2m\002'
}

prompt_time() {
  case "${1:-24h}" in
    12h) date '+%I:%M:%S %p' ;;
    *) date '+%H:%M:%S' ;;
  esac
}

prompt_short_dir() {
  local path="${1:-$PWD}"
  local home="${HOME:-}"

  if [ -n "$home" ] && [ "$path" = "$home" ]; then
    printf '~'
    return 0
  fi
  if [ -n "$home" ] && [ "${path#"$home"/}" != "$path" ]; then
    printf '~/%s' "${path#"$home"/}"
    return 0
  fi
  printf '%s' "$path"
}

prompt_git_branch() {
  command -v git >/dev/null 2>&1 || return 0
  local branch=""
  branch="$(git branch --show-current 2>/dev/null)" || return 0
  if [ -n "$branch" ]; then
    printf ' (%s)' "$branch"
  fi
}

prompt_build() {
  local time_fmt show_git sep accent
  local time_text dir_text git_text accent_code reset_code dim_code

  time_fmt="$(prompt_config_value time_format 24h)"
  show_git="$(prompt_config_value show_git true)"
  sep="$(prompt_config_value separator '::')"
  accent="$(prompt_config_value accent cyan)"

  time_text="$(prompt_time "$time_fmt")"
  dir_text="$(prompt_short_dir "$PWD")"
  git_text=""
  if prompt_truthy "$show_git"; then
    git_text="$(prompt_git_branch)"
  fi

  accent_code="$(prompt_color_code "$accent")"
  reset_code="$(prompt_reset_code)"
  dim_code="$(prompt_dim_code)"

  printf '%s%s%s %s %s%s%s%s\n$ ' \
    "$dim_code" "$time_text" "$reset_code" "$sep" \
    "$accent_code" "$dir_text" "$reset_code" "$git_text"
}

prompt_apply() {
  PS1="$(prompt_build)"
}

if [ "${SIMPLE_PROMPT_AUTO_APPLY:-1}" = "1" ]; then
  PROMPT_COMMAND="prompt_apply${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
