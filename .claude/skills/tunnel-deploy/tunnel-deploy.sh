#!/usr/bin/env bash
# New tunnelto tunnel to the backend, point the frontend prod build at it, commit + push.
set -euo pipefail

PORT=8080
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
UI="$ROOT/ui-personal-routine-manager"
LOG="${TMPDIR:-/tmp}/tunnelto-$PORT.log"

branch="$(git -C "$UI" rev-parse --abbrev-ref HEAD)"
[[ "$branch" == main ]] || { echo "ui repo is on '$branch'; switch to main (deploy runs from main)." >&2; exit 1; }

# Anonymous accounts allow one active tunnel: stop the old one first.
pkill -x tunnelto 2>/dev/null || true
for _ in {1..10}; do pgrep -x tunnelto >/dev/null || break; sleep 1; done

url=""
for _ in {1..5}; do
  nohup tunnelto "$PORT" >"$LOG" 2>&1 &
  pid=$!
  disown
  for _ in {1..20}; do
    host="$(grep -oE '[a-z0-9]+(-[a-z0-9]+)+\.tunnel\.to' "$LOG" | head -1 || true)"
    if [[ -n "$host" ]]; then url="https://$host"; break 2; fi
    kill -0 "$pid" 2>/dev/null || break   # exited, e.g. old tunnel slot not released yet
    sleep 1
  done
  kill "$pid" 2>/dev/null || true
  sleep 3
done
[[ -n "$url" ]] || { echo "No tunnel URL found. tunnelto output:" >&2; cat "$LOG" >&2; exit 1; }
echo "Tunnel: $url (pid $pid, log $LOG)"

sed -i '' "s|^VITE_API_BASE_URL=.*|VITE_API_BASE_URL=$url|" "$UI/.env.production"
if git -C "$UI" diff --quiet -- .env.production; then
  echo "Host unchanged; nothing to commit."
  exit 0
fi
git -C "$UI" commit -m "chore: update production API tunnel URL" -- .env.production
git -C "$UI" push
