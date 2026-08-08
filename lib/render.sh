#!/usr/bin/env bash
# Column helpers for trace-tail. Sourced by bin/trace-tail and the tests.

TT_DEFAULT_WIDTH=72

# tt_field <line> <key>: first quoted value for key.
tt_field() {
  local line=$1 key=$2
  printf '%s\n' "$line" |
    sed -n 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' |
    head -n 1
}

# tt_number_field <line> <key>: first bare number for key.
tt_number_field() {
  local line=$1 key=$2
  printf '%s\n' "$line" |
    sed -n 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' |
    head -n 1
}

# tt_config_number <file> <key> <fallback>: numeric config value.
tt_config_number() {
  local file=$1 key=$2 fallback=$3 value
  if [ -r "$file" ]; then
    value=$(sed -n 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$file" | head -n 1)
    if [ -n "$value" ]; then
      printf '%s' "$value"
      return 0
    fi
  fi
  printf '%s' "$fallback"
}

# tt_truncate <text> <width>: cut with an ellipsis when too long.
tt_truncate() {
  local text=$1 width=$2
  if [ "${#text}" -le "$width" ]; then
    printf '%s' "$text"
  else
    printf '%s...' "${text:0:$((width - 3))}"
  fi
}

# tt_pad <text> <width>: left align inside a fixed column.
tt_pad() {
  printf '%-*s' "$2" "$1"
}

# tt_level_rank <level>: numeric severity used by the filter.
tt_level_rank() {
  case $(printf '%s' "$1" | tr '[:lower:]' '[:upper:]') in
    TRACE) printf '0' ;;
    DEBUG) printf '1' ;;
    INFO) printf '2' ;;
    WARN|WARNING) printf '3' ;;
    ERROR|ERR) printf '4' ;;
    FATAL) printf '5' ;;
    *) printf '2' ;;
  esac
}

# tt_level_name <level>: short upper case label.
tt_level_name() {
  case $(printf '%s' "$1" | tr '[:lower:]' '[:upper:]') in
    '') printf 'INFO' ;;
    WARNING) printf 'WARN' ;;
    ERR) printf 'ERROR' ;;
    *) printf '%s' "$1" | tr '[:lower:]' '[:upper:]' ;;
  esac
}

# tt_time <line>: clock part of a timestamp.
tt_time() {
  local raw
  raw=$(tt_field "$1" ts)
  [ -n "$raw" ] || raw=$(tt_number_field "$1" ts)
  if [ -z "$raw" ]; then
    printf '%s' '--:--:--'
  elif [ "${#raw}" -ge 19 ]; then
    printf '%s' "${raw:11:8}"
  else
    printf '%s' "$raw"
  fi
}

# tt_render_line <line> [width]: print one aligned row.
tt_render_line() {
  local line=$1 width=${2:-$TT_DEFAULT_WIDTH}
  local ts level event msg note
  ts=$(tt_time "$line")
  level=$(tt_level_name "$(tt_field "$line" level)")
  event=$(tt_field "$line" event)
  msg=$(tt_field "$line" msg)
  [ -n "$msg" ] || msg=$(tt_field "$line" message)
  [ -n "$event" ] || event='trace'
  note=''
  if declare -F tt_ssh_note >/dev/null 2>&1; then
    note=$(tt_ssh_note "$line")
  fi
  printf '%s  %s  %s  %s' "$ts" "$(tt_pad "$level" 5)" \
    "$(tt_pad "$(tt_truncate "$event" 13)" 13)" "$(tt_truncate "$msg" "$width")"
  [ -n "$note" ] && printf '  [%s]' "$note"
  printf '\n'
}
