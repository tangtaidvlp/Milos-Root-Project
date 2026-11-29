#!/usr/bin/env bash
# New tunnelto tunnel to the backend, point the frontend prod build at it, commit + push.
set -euo pipefail   # exit on error, on unset variables, and on failure anywhere in a pipe

PORT=8080                                               # local backend port to expose
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"          # workspace root (3 levels up from this script)
UI="$ROOT/ui-personal-routine-manager"                  # frontend repo
LOG="${TMPDIR:-/tmp}/tunnelto-$PORT.log"                # where tunnelto output goes

branch="$(git -C "$UI" rev-parse --abbrev-ref HEAD)"    # current branch of the frontend repo
[[ "$branch" == main ]] || { echo "ui repo is on '$branch'; switch to main (deploy runs from main)." >&2; exit 1; }   # stop unless on main

# Anonymous accounts allow one active tunnel: stop the old one first.
pkill -x tunnelto 2>/dev/null || true                                     # kill any running tunnelto (ignore if none)
for _ in {1..10}; do pgrep -x tunnelto >/dev/null || break; sleep 1; done # wait up to 10s for it to exit

url=""                                                  # tunnel URL, empty until found
for _ in {1..5}; do                                     # up to 5 attempts to start a tunnel
  nohup tunnelto "$PORT" >"$LOG" 2>&1 &                 # start tunnel in background, survives terminal close
  pid=$!                                                # remember its process id
  disown                                                # detach it from this shell
  for _ in {1..20}; do                                  # check the log for up to 20s
    host="$(grep -oE '[a-z0-9]+(-[a-z0-9]+)+\.tunnel\.to' "$LOG" | head -1 || true)"   # pull the *.tunnel.to host from the log
    if [[ -n "$host" ]]; then url="https://$host"; break 2; fi                          # found it: leave both loops
    kill -0 "$pid" 2>/dev/null || break   # exited, e.g. old tunnel slot not released yet
    sleep 1                                             # wait before checking again
  done
  kill "$pid" 2>/dev/null || true                       # no URL this attempt: stop this tunnel
  sleep 3                                               # give the server time to free the slot
done
[[ -n "$url" ]] || { echo "No tunnel URL found. tunnelto output:" >&2; cat "$LOG" >&2; exit 1; }   # all attempts failed: show log, exit
echo "Tunnel: $url (pid $pid, log $LOG)"                # report the new tunnel

sed -i '' "s|^VITE_API_BASE_URL=.*|VITE_API_BASE_URL=$url|" "$UI/.env.production"   # write the URL into the prod env file
if git -C "$UI" diff --quiet -- .env.production; then  # file unchanged (same URL as before)?
  echo "Host unchanged; nothing to commit."             # tell the user
  exit 0                                                # nothing to deploy
fi
git -C "$UI" commit -m "chore: update production API tunnel URL" -- .env.production   # commit only the env file
git -C "$UI" push                                       # push to main, which triggers the frontend deploy
