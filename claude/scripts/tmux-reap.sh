#!/usr/bin/env bash
# Kill tmux sessions nobody is using.
#
#   tmux-reap.sh [--dry-run] [--idle-hours N]
#
# A session is killed only when ALL of these hold:
#   - no client is attached to it
#   - nothing has happened in it for N hours (default 24; session_activity)
#   - it is unnamed (tmux's default numeric name, e.g. "42") or claude-/Codex-
#     prefixed. A session you gave a name to is yours on purpose and is kept.
#   - every pane is sitting at an idle shell prompt. A pane running nvim, a
#     server, a REPL, a long build... keeps the whole session.
#   - it is not the session this script is running inside
#
# Every decision is printed, one per session:
#   KILLED|KEPT|WOULD-KILL <TAB> session <TAB> reason
# followed by a one-line summary. Exit 0 even when nothing was killed.

set -euo pipefail
export PATH="$HOME/.nix-profile/bin:/run/current-system/sw/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

IDLE_HOURS=24
DRY_RUN=0
SHELLS=' zsh -zsh bash -bash sh -sh fish -fish login '

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --idle-hours) IDLE_HOURS="$2"; shift 2 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed 's/^# \{0,1\}//; $d'; exit 0 ;;
    *) printf 'unknown argument: %s\n' "$1" >&2; exit 2 ;;
  esac
done

command -v tmux >/dev/null || { echo "tmux not found on PATH" >&2; exit 2; }
if ! tmux list-sessions >/dev/null 2>&1; then
  echo "no tmux server running -- nothing to do"; exit 0
fi

now=$(date +%s)
ttl=$(( IDLE_HOURS * 3600 ))
self=""
[ -n "${TMUX:-}" ] && self=$(tmux display-message -p '#{session_name}' 2>/dev/null || true)

killed=0 kept=0
say() { printf '%s\t%s\t%s\n' "$1" "$2" "$3"; }

while IFS='|' read -r name attached activity; do
  if [ "$name" = "$self" ]; then say KEPT "$name" "this script is running in it"; kept=$((kept+1)); continue; fi
  if [ "$attached" != "0" ]; then say KEPT "$name" "attached"; kept=$((kept+1)); continue; fi

  case "$name" in
    *[!0-9]*|'') case "$name" in
                   claude-*|Codex-*) ;;
                   *) say KEPT "$name" "named session -- yours on purpose"; kept=$((kept+1)); continue ;;
                 esac ;;
  esac

  idle=$(( now - activity ))
  if [ "$idle" -lt "$ttl" ]; then
    say KEPT "$name" "active $(( idle / 3600 ))h ago, under ${IDLE_HOURS}h"; kept=$((kept+1)); continue
  fi

  busy=""
  while read -r cmd; do
    case "$SHELLS" in *" $cmd "*) ;; *) busy="$cmd" ;; esac
  done < <(tmux list-panes -s -t "=$name" -F '#{pane_current_command}')
  if [ -n "$busy" ]; then say KEPT "$name" "a pane is running $busy"; kept=$((kept+1)); continue; fi

  reason="detached, idle $(( idle / 86400 ))d $(( idle % 86400 / 3600 ))h"
  if [ "$DRY_RUN" = "1" ]; then
    say WOULD-KILL "$name" "$reason"; killed=$((killed+1))
  elif tmux kill-session -t "=$name" 2>/dev/null; then
    say KILLED "$name" "$reason"; killed=$((killed+1))
  else
    say KEPT "$name" "kill-session failed"; kept=$((kept+1))
  fi
done < <(tmux list-sessions -F '#{session_name}|#{session_attached}|#{session_activity}')

verb=$([ "$DRY_RUN" = "1" ] && echo "would kill" || echo "killed")
printf 'summary: %s %d, kept %d (idle threshold %sh)\n' "$verb" "$killed" "$kept" "$IDLE_HOURS"
