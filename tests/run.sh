#!/usr/bin/env bash
# Plain shell checks for the trace-tail helpers.
set -u

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$ROOT_DIR/lib/render.sh"
. "$ROOT_DIR/lib/ssh_events.sh"

checks=0
fails=0

check_equal() {
  local label=$1 expected=$2 actual=$3
  checks=$((checks + 1))
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s (want %s, got %s)\n' "$label" "$expected" "$actual"
    fails=$((fails + 1))
  fi
}

line='{"ts":"2024-05-02T12:04:01Z","level":"warn","event":"ssh.connect","msg":"alias=bastion ready"}'

check_equal "field msg" "alias=bastion ready" "$(tt_field "$line" msg)"
check_equal "level name" "WARN" "$(tt_level_name warn)"
check_equal "level rank" "3" "$(tt_level_rank WARN)"
check_equal "time slice" "12:04:01" "$(tt_time "$line")"
check_equal "truncate" "abcd..." "$(tt_truncate abcdefghij 7)"
check_equal "pad" "ok   " "$(tt_pad ok 5)"
check_equal "ssh kind" "connect" "$(tt_ssh_kind ssh.connect)"
check_equal "ssh note" "connect bastion" "$(tt_ssh_note "$line")"
check_equal "config width" "72" "$(tt_config_number "$ROOT_DIR/config/trace-tail.json" max_message 72)"

checks=$((checks + 1))
rendered=$(tt_render_line "$line" 20)
case "$rendered" in
  *WARN*ssh.connect*) printf 'ok   render line\n' ;;
  *) printf 'fail render line (%s)\n' "$rendered"; fails=$((fails + 1)) ;;
esac

if [ "$fails" -ne 0 ]; then
  printf '%d of %d checks failed\n' "$fails" "$checks"
  exit 1
fi
printf 'all %d checks passed\n' "$checks"
