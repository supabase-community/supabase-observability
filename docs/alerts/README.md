# Alerts

vmalert reads the metrics store every minute and checks it against the rules
in `config/alerts/rules/`. When a rule matches, Alertmanager sends a message
to Slack, to Discord, or to any other address that accepts a webhook.

```
                 metrics                 alerts                    messages
metrics store ─────────────►  vmalert  ───────────►  Alertmanager ───────────►  Slack, Discord
      ▲                          │                                              or a webhook
      └──────────────────────────┘
        which alerts are open
```

The rules follow Supabase's
[detection checks](https://supabase.com/docs/guides/observability/detecting).
Supabase describes the thresholds of those checks as starting points that
operators can change, and the same is true of the rules in this repo. An alert
shows where to look, and it does not prove a cause.

## Start alerts

The alerts read metrics, so [start metrics](../README.md#start-metrics) first.

**Step 1.** If the metrics stack was already running before you pulled the
alerts, start it again. `postgres-exporter` then loads the queries that the
connection and session alerts need:

```bash
make up-metrics
```

**Step 2.** If your `.env` has no `ALERTS_RECEIVER` line, because you created
the file before alerts were added, copy the alert settings into it. Without
them, `make up-alerts` stops with
`environment variable "ALERTS_WEBHOOK_URL" required by secret ... is not set`:

```bash
{ echo; sed -n '/^# -- Alerts/,/^ALERTS_WEBHOOK_URL/p' .env.example; } >> .env
```

Then choose where messages go, in `.env`:

| `ALERTS_RECEIVER` | Where messages go | `ALERTS_WEBHOOK_URL` |
| --- | --- | --- |
| `none` (default) | Nowhere. Alertmanager lists the alerts at <http://127.0.0.1:9093> | Not used |
| `slack` | A Slack channel | The address of a [Slack incoming webhook](https://docs.slack.dev/messaging/sending-messages-using-incoming-webhooks/) |
| `discord` | A Discord channel | The address of a [Discord channel webhook](https://support.discord.com/hc/en-us/articles/228383668-Intro-to-Webhooks) |
| `webhook` | Your own service, as JSON in a POST request | The address of your service |
| `custom` | Email or anything else Alertmanager supports | Depends on your file, see [Send alerts by email or to several places](#send-alerts-by-email-or-to-several-places) |

**Step 3.** Start vmalert and Alertmanager:

```bash
make up-alerts
```

Without `make`:

```bash
docker network inspect supabase-observability >/dev/null 2>&1 || docker network create supabase-observability
docker compose -f docker-compose.o11y-alerts.yml up -d
```

**Step 4.** Send a test alert. Alertmanager starts even when
`ALERTS_WEBHOOK_URL` is empty or wrong, so the test is the only proof that
messages arrive:

```bash
docker exec supabase-observability-alertmanager amtool alert add TestAlert \
  --alertmanager.url=http://127.0.0.1:9093 \
  --annotation='summary="Test alert"' \
  --annotation='description="Messages from Alertmanager arrive."'
```

The message arrives after about 30 seconds. If no message arrives, the reason
is in Alertmanager's log:

```bash
docker logs supabase-observability-alertmanager 2>&1 | grep 'Notify failed'
```

| Text in the log | Reason |
| --- | --- |
| `open /run/secrets/alerts_webhook_url: no such file or directory` | `ALERTS_WEBHOOK_URL` is empty. Set it in `.env` and run `make up-alerts` again |
| `unexpected status code 404` | The webhook address is wrong, or the webhook was deleted |

**Step 5.** Check that vmalert loaded all rules without errors. Open
<http://127.0.0.1:8880/vmalert/groups>, which lists each rule with the time of
its last check and any error. Every alert can fire a few minutes after
`make up-alerts`.

## What each alert means

| Alert | Fires when |
| --- | --- |
| [`ConnectionPressure`](#connectionpressure) | Client connections reach 80% of `max_connections` |
| [`LongRunningQuery`](#longrunningquery) | A query has been running for more than 30 seconds |
| [`IdleInTransaction`](#idleintransaction) | A session has kept a transaction open for more than 30 seconds without running a query |
| [`BlockingSessions`](#blockingsessions) | A session holds a lock that another session is waiting for |
| [`MetricsMissing`](#metricsmissing) | Metrics that the alerts need have been missing for five minutes |

### ConnectionPressure

The alert counts client connections of every role and compares them with
Postgres' `max_connections` setting. A client can be refused before 100%,
because Postgres reserves some connections and roles can have limits of their
own.

**What to check:** The **Database Connections** panel on the Overview shows
which role holds the connections.
[When a panel turns red](../dashboards/README.md#when-a-panel-turns-red)
explains what to do for each role.

### LongRunningQuery

The alert looks at the longest active query in the `postgres` database once a
minute. A backup with `pg_dump`, a migration or an index build also runs for
more than 30 seconds, and the alert fires for those too. If your backup runs
every night, [silence the alert](#silence-an-alert) for that time or
[raise the threshold](#change-a-threshold).

**What to check:** List the open transactions with the command in
[When a panel turns red](../dashboards/README.md#when-a-panel-turns-red). Find
out what a query is for before you cancel it. Its age alone is not a reason.

### IdleInTransaction

A session that opened a transaction and then stopped sending queries keeps its
locks and keeps `VACUUM` from removing old rows. This usually comes from
application code that calls another service, or waits for a user, between
`BEGIN` and `COMMIT`.

**What to check:** Use the same command as for
[`LongRunningQuery`](#longrunningquery). The `application_name` and `query`
columns show which part of your application opened the transaction.

### BlockingSessions

The alert fires when a blocking session is there in two checks in a row, one
minute apart, because most lock waits last only milliseconds.

**What to check:** List each waiting session with the sessions that block it:

```bash
docker exec supabase-db psql -U supabase_admin -d postgres -c \
  "select pid, pg_blocking_pids(pid) as blocked_by, now() - query_start as waiting_for, left(query, 80) as query
   from pg_stat_activity
   where wait_event_type = 'Lock'
   order by query_start;"
```

Studio's **Database Connections** page, under Observability, shows the same.

### MetricsMissing

A rule finds nothing when its metrics are missing, which looks the same as a
healthy system. This alert tells the two apart. It names the job whose metrics
are missing. The job `storage_api` is Storage, which pushes its metrics instead
of being scraped. For Storage, the alert fires about ten minutes after the last
push, because a query still finds a pushed metric for five minutes.

**What to check:** For `supabase-postgres`, check first that Postgres runs and
accepts connections with `docker ps` and `docker logs supabase-db`. If you have
just updated this repo, run `make up-metrics`. For `storage_api`, check that
Storage runs with `docker ps` and `docker logs supabase-storage`, and that the
container has the metrics settings, with the `docker inspect supabase-storage`
command in the troubleshooting section linked below. For every other job, follow
[Troubleshooting: a metrics job shows 0 or is missing](../metrics/README.md#troubleshooting-a-metrics-job-shows-0-or-is-missing).

## Who runs which detection check

Some of Supabase's detection checks need a person or an AI agent to read the
result, or need data that the metrics store does not hold. The table shows
where each check runs in a self-hosted setup.

| Supabase's detection check | Runs as |
| --- | --- |
| Check connection pressure | Alert `ConnectionPressure` |
| Find long-running sessions and blockers | Alerts `LongRunningQuery`, `IdleInTransaction` and `BlockingSessions` |
| Review advisor findings, Review performance advisors | An AI agent, through Studio's MCP server |
| Compare query execution time | An AI agent, through Studio's MCP server. One series for every query would make the metrics store many times larger |
| Inspect cache misses | The **Cache hit ratio** panel on the Overview. Supabase suggests no fixed threshold for it, so there is no alert |
| Collect size and connection measurements | `postgres-exporter` collects both every minute, and the Overview shows them |

### Let an AI agent run the other checks

Self-hosted Studio includes an MCP server, which gives an AI agent such as
Claude Code or Cursor access to your project. The gateway blocks every
connection to it by default. Follow
[Enabling MCP Server Access](https://supabase.com/docs/guides/self-hosting/enable-mcp)
to open it, and connect only through an SSH tunnel or a VPN, because the
server has no login of its own.

Add `read_only=true` to the address in your MCP client, so that the agent
cannot change the database. With the SSH tunnel from Supabase's guide, the
address is:

```
http://localhost:8080/mcp?read_only=true
```

| Detection check | Tool the agent uses |
| --- | --- |
| Review advisor findings | `get_issues` with the type `security` and the severity `warning`. If your Studio version has no `get_issues` tool, use `get_advisors` with the type `security` |
| Review performance advisors | `get_issues` or `get_advisors` with the type `performance` |
| Compare query execution time | `execute_sql`, with the query from [Supabase's detection checks](https://supabase.com/docs/guides/observability/detecting#performance). The agent has to save the results of three runs, one hour apart |

The MCP server also has a `query_logs` tool. It reads Supabase's own log
service, which runs only with Supabase's `docker-compose.logs.yml` override. It
does not read the VictoriaLogs or Loki store of this project. To search those
logs, see [logs/README.md](../logs/README.md).

## Change how alerts work

### Change a threshold

Edit the rule in `config/alerts/rules/`. vmalert loads the changed file within
a minute, without a restart. If the file has a mistake, vmalert keeps the
rules it had and writes the reason to its log:

```bash
docker logs supabase-observability-vmalert 2>&1 | grep 'cannot parse'
```

To add rules of your own, add a `.yaml` file to the same folder.

### Silence an alert

Open <http://127.0.0.1:9093> and choose **Silence** next to the alert, or
**New Silence** to prepare for planned work. Alertmanager keeps silences in
the `alertmanager_data` volume, so a restart does not remove them.

### Send alerts by email or to several places

Write your own Alertmanager file as `config/alerts/receivers/custom.yaml` and
set `ALERTS_RECEIVER=custom` in `.env`. Git ignores this file, so passwords in
it are not committed. An example for email:

```yaml
route:
  receiver: email
  group_by: [alertname]
  group_interval: 1m

receivers:
  - name: email
    email_configs:
      - to: you@example.com
        from: alerts@example.com
        smarthost: smtp.example.com:587
        auth_username: alerts@example.com
        auth_password: your-smtp-password
        send_resolved: false
```

[Alertmanager's configuration reference](https://prometheus.io/docs/alerting/latest/configuration/)
lists every receiver it supports. After a change to the file, restart
Alertmanager:

```bash
docker compose -f docker-compose.o11y-alerts.yml up -d --force-recreate alertmanager
```

### How often messages repeat

Alertmanager groups alerts with the same name into one message. When another
alert with the same name opens, for example because a second service stops, a
new message that lists all of them follows within about a minute. Alertmanager
repeats a message every four hours while the alert stays open. It sends no
message when an alert clears.

## See alerts in Grafana

vmalert saves the state of each alert in the metrics store. In Grafana's
Explore, this query shows when each alert was open:

```
ALERTS{alertstate="firing"}
```

## Security considerations

- vmalert (`8880`) and Alertmanager (`9093`) have no login. Both listen on
  `127.0.0.1` only, like every other port in this stack. To open them from
  another computer, use an SSH tunnel.
- Alert messages leave your server. They contain the names of services,
  numbers and percentages, and never the text of a query, a user or an IP
  address.
- Compose gives `ALERTS_WEBHOOK_URL` to Alertmanager as a file, so the address
  does not show up in `docker inspect`. It is still in clear text in `.env`.

## Stop alerts

```bash
make down-alerts
```

| Goal | Command |
| --- | --- |
| Stop, keep silences | `make down-alerts` |
| Stop and delete silences | `docker compose -f docker-compose.o11y-alerts.yml down -v` |

The alert states that vmalert saved stay in the metrics store until
`METRICS_RETENTION_PERIOD` removes them.

## Known limitations

See [known-limitations.md](known-limitations.md).
