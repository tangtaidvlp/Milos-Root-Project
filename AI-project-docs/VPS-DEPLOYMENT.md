# Deploying on a VPS

Decided 2026-12-31: one VPS, not Railway or AWS. Email goes through SMTP (Resend free plan suggested). Not tried yet; correct this file as you go.

## Before real users

- B021 (security hardening) is merged (2026-12-31): deploy backend `main` from that day or later, with its `Caddyfile`.

## 1. Pick the VPS

- 2 GB memory or more (the 1 GB EC2 ran short). Ubuntu LTS. Ports 80 and 443 open; SSH with a key only.
- Outgoing SMTP must work. Test on the server; one of the two is enough:

      nc -vz smtp.resend.com 587
      nc -vz smtp.resend.com 2587      # then use MAIL_PORT=2587

## 2. DNS (Namecheap)

- `api.milosbytomm.site`: A record to the VPS address. Caddy needs it to get the HTTPS certificate.
- The records Resend shows when you add `milosbytomm.site` there.
- Leave `milosbytomm.site` as it is: GitHub Pages serves the frontend.

## 3. Backend

    curl -fsSL https://get.docker.com | sh
    git clone https://github.com/tangtaidvlp/Milos-Personal-Routine-Assistant.git /opt/app
    cd /opt/app && cp .env.example .env && chmod 600 .env      # fill it, see below
    docker build -t routinemanager:local .
    docker compose -f docker-compose.prod.yml up -d caddy app database

- Limit container logs, or they slowly fill the disk: before the first start put `{"log-driver":"json-file","log-opts":{"max-size":"10m","max-file":"3"}}` in `/etc/docker/daemon.json` and run `systemctl restart docker`.
- Alloy (Grafana) is left out. Add `alloy` to the last command once the `GRAFANA_*` values are set.

`.env` (never commit it):

    APP_IMAGE=routinemanager:local
    DB_PASSWORD=<long random>
    GEMINI_API_KEY=<key>
    JWT_SECRET=<output of: openssl rand -base64 48>
    API_DOMAIN=api.milosbytomm.site
    APP_CORS_ALLOWED_ORIGINS=https://milosbytomm.site
    SBA_USER=<name>
    SBA_PASSWORD=<long random>
    MAIL_HOST=smtp.resend.com
    MAIL_PORT=587
    MAIL_USERNAME=resend
    MAIL_PASSWORD=<Resend API key>
    MAIL_FROM="Milos <no-reply@milosbytomm.site>"

- `APP_CORS_ALLOWED_ORIGINS`: the example file says `app.milosbytomm.site`, which has no DNS record. With the wrong value the browser blocks every call.
- The app doesn't start when `JWT_SECRET`, `SBA_*` or `MAIL_*` is blank.
- Limits per address: 5 sign-ups a day and 10 password checks per 15 minutes. People behind one shared network share them. SMTP must support STARTTLS (587 or 2587, not 465).
- Set `DB_PASSWORD` before the first start; later changes to it don't change the database's password.

## 4. Frontend

When the backend answers: GitHub → `ui-personal-routine-manager` → Actions → "Deploy to GitHub Pages" → Run workflow. The live site is from 2026-12-17; its sign-up doesn't have the email code step.

## 5. Check

1. `curl https://api.milosbytomm.site/actuator/info` → 200 with the build's commit.
2. Sign up on https://milosbytomm.site with a real address: the code arrives, not in spam.
3. No email? `docker compose -f docker-compose.prod.yml logs app | grep "verification email"`, then Resend's log.

## Later

- Update: `git pull`, the last two commands of step 3, then `docker compose -f docker-compose.prod.yml restart caddy` if the `Caddyfile` changed.
- Backup (the VPS holds the only copy): `docker compose -f docker-compose.prod.yml exec -T database pg_dump -U postgres -Fc postgres > milos-$(date +%F).dump`, and copy it off the server.
- The "CD" workflow in the backend repo only works with AWS. Replace it once the VPS runs.
