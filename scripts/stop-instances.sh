#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
shopt -s nullglob
for file in pids/app-*.pid; do
  pid=$(cat "$file")
  if [[ "$pid" =~ ^[0-9]+$ ]] && [[ -r "/proc/$pid/cmdline" ]] &&
    [[ "$(readlink -f "/proc/$pid/cwd")" == "$ROOT" ]]; then
    command_line=$(tr '\0' ' ' < "/proc/$pid/cmdline")
    if [[ "$command_line" == *" -jar ./ticket4u-start/target/ticket4u-start-0.0.1-SNAPSHOT.jar "* ]]; then
      kill "$pid"
      for ((i=0; i<30; i++)); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 1
      done
      if kill -0 "$pid" 2>/dev/null; then
        echo "Application did not stop (PID $pid)." >&2
        exit 1
      fi
    fi
  fi
  rm -f "$file"
done
