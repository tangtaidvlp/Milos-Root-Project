#!/usr/bin/env bash
# Upsert KEY=VALUE lines from a local file into /opt/app/.env on the EC2 box (via SSM),
# then optionally recreate compose services so they pick up the new values.
# Usage: ec2-env.sh <env-file> [service...]
# shortcut: values travel as SSM command parameters (visible to ssm:ListCommands in this account);
#   fine while the AWS account is owner-only, move to SSM Parameter Store if others get access.
set -euo pipefail

file=${1:?usage: ec2-env.sh <env-file> [service...]}
shift
instance=${EC2_INSTANCE_ID:-i-054b5339fc03349f2}
export AWS_REGION=${AWS_REGION:-ap-southeast-1}

# Keep only KEY=VALUE lines; refuse malformed or empty values (an empty value would wipe a prod secret).
payload=$(grep -vE '^\s*(#|$)' "$file")
bad=$(grep -vE '^[A-Za-z_][A-Za-z0-9_]*=.+$' <<<"$payload" | cut -d= -f1 || true)
[ -z "$bad" ] || { echo "Malformed or empty: $bad" >&2; exit 1; }
[[ "$*" =~ ^[a-z0-9_\ -]*$ ]] || { echo "Bad service name: $*" >&2; exit 1; }
echo "Keys -> $instance:/opt/app/.env: $(cut -d= -f1 <<<"$payload" | paste -sd' ' -)"

params=$(jq -n --arg add "$(base64 <<<"$payload" | tr -d '\n')" --arg svc "$*" '{commands: [
  "set -eu && cd /opt/app && umask 077 && cp -p .env .env.bak",
  "echo \($add) | base64 -d > .env.add",
  "awk -F= '\''NR==FNR{k[$1]; next} !($1 in k)'\'' .env.add .env | cat - .env.add > .env.new",
  "mv .env.new .env && rm .env.add",
  (if $svc != "" then "docker compose -f docker-compose.prod.yml up -d \($svc)" else empty end)
]}')

cmd_id=$(aws ssm send-command --instance-ids "$instance" --document-name AWS-RunShellScript \
  --comment "ec2-env: update .env" --parameters "$params" --query Command.CommandId --output text)
aws ssm wait command-executed --command-id "$cmd_id" --instance-id "$instance" && ok=1 || ok=0
aws ssm get-command-invocation --command-id "$cmd_id" --instance-id "$instance" \
  --query '[Status, StandardOutputContent, StandardErrorContent]' --output text
[ "$ok" = 1 ]
