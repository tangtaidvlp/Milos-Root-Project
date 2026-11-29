---
name: tunnel-deploy
description: Start a new tunnelto tunnel to the backend (port 8080), write its host to ui-personal-routine-manager/.env.production, commit only that file and push main (triggers the frontend deploy).
user-invocable: true
disable-model-invocation: true
---

Run:

```bash
bash "${CLAUDE_SKILL_DIR}/tunnel-deploy.sh"
```

The script:
1. Stops any running `tunnelto` (anonymous accounts allow one active tunnel), then starts `tunnelto 8080` in the background. Output goes to `$TMPDIR/tunnelto-8080.log`.
2. Reads the new `https://<name>.tunnel.to` host and sets `VITE_API_BASE_URL` in `ui-personal-routine-manager/.env.production`.
3. Commits only `.env.production` in the ui repo and pushes `main`.

Report the new URL and the pushed commit. If the script fails, show its output and stop. Do not work around the failure with other commands.
