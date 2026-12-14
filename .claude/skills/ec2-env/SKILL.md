---
name: ec2-env
description: Add or update KEY=VALUE secrets in /opt/app/.env on the prod EC2 box (via AWS SSM), then optionally recreate compose services. Use when asked to push env vars/secrets to EC2.
user-invocable: true
disable-model-invocation: true
---

Input: a local gitignored file of `KEY=VALUE` lines (default `ms-personal-routine-manager/.env.prod`), plus optional compose service names to recreate.

Run from the workspace root:

```bash
bash "${CLAUDE_SKILL_DIR}/ec2-env.sh" ms-personal-routine-manager/.env.prod alloy
```

The script:
1. Validates the file (comments and blank lines skipped; empty values refused, so a prod secret is never wiped).
2. Via SSM on `EC2_INSTANCE_ID` (default `i-054b5339fc03349f2`, `ap-southeast-1`): backs up `.env` to `.env.bak`, drops lines whose key is in the input, appends the input lines. Other keys are untouched; file stays `600`.
3. Runs `docker compose -f docker-compose.prod.yml up -d <services>` if services were given.
4. Prints key names only (never values) and the SSM status.

Needs local AWS credentials with `ssm:SendCommand` and `ssm:GetCommandInvocation`, plus `jq`.

Rules:
- Never print, echo or commit the values. Never read the input file into the conversation.
- Never pass a tracked file (e.g. `.env.example`) as input.
- If the script fails, show its output and stop. Do not work around it with other commands.
