# Quickstart: Enable CloudWatch logs

Run from a machine with AWS CLI admin access, region `ap-southeast-1`.

## 1. One-off AWS setup (before first deploy)

IAM: already done (managed policy `AllowPushLogsToCloudWatch` on `EC2-SSM-Milos`).

```bash
for s in app caddy database; do
  aws logs create-log-group --log-group-name /routinemanager/$s
  aws logs put-retention-policy --log-group-name /routinemanager/$s --retention-in-days 60
done
```

## 2. Deploy

Run the CD workflow. Expected: SSM status `Success`.

## 3. Validate

| # | Check | Expected | Covers |
|---|---|---|---|
| V1 | `aws logs tail /routinemanager/app --since 10m` | Spring startup lines | US1, SC-001 |
| V2 | Same for `caddy`, `database` | Their own lines, each in its own group | US1-4 |
| V3 | On the box: `docker logs --tail 20 app-app-1` | Recent lines | US2, FR-005 |
| V4 | Run deploy again, then `aws logs describe-log-streams --log-group-name /routinemanager/app` | Old and new streams; old one still readable | US1-2, SC-002 |
| V5 | Stop/start the instance, then V1 | New stream, previous run still there | US1-3 |
| V6 | `aws logs describe-log-groups --log-group-name-prefix /routinemanager` | `retentionInDays: 60` on all 3 | FR-003 |
| V7 | `aws iam detach-role-policy --role-name EC2-SSM-Milos --policy-arn arn:aws:iam::038462789005:policy/AllowPushLogsToCloudWatch`, `on the box `docker compose -f docker-compose.prod.yml up -d --force-recreate app``, call the API, then `attach-role-policy` with the same args | Container starts, API answers | FR-004, SC-003 |
| V8 | Locally: `docker compose -f docker-compose.prod.yml -f docker-compose.dev.yml config \| grep -c awslogs` | `0` | FR-008 |
