# Alerts known limitations

What the alerts cannot see, and where they work differently from Supabase's
detection checks.

## Problems the alerts do not report

| Problem | Why no alert fires |
| --- | --- |
| A query or transaction that ends before the alert sees it | The collector reads Postgres once a minute, and `LongRunningQuery` and `IdleInTransaction` report only what is older than 30 seconds at a reading. They can miss a query or a transaction that lasts less than 90 seconds |
| A short lock wait | `BlockingSessions` asks for a blocking session in two readings in a row, so it can miss a lock wait that lasts less than two minutes |
| The server, the metrics store, vmalert or Alertmanager is down | Nothing is left that could send a message. Check from another machine that your server answers |
| Storage stops sending metrics | Storage pushes its metrics and has no `up` metric, so `MetricsMissing` does not cover it |
| An inactive replication slot | None of Supabase's detection checks covers replication slots. **Inactive replication slots** on the Overview shows them |

## Differences from Supabase's detection checks

| Alert | Supabase's detection check | This alert |
| --- | --- | --- |
| `LongRunningQuery`, `IdleInTransaction` | Lists every kind of session | Looks at client sessions only. Realtime's replication connection stays active for as long as Realtime runs, so the alert would never clear |
| `BlockingSessions` | Reports every blocking session at the time of the check | Fires when a session blocks another one in two checks in a row, because a check every minute would otherwise report lock waits that last milliseconds |

## Limits that come from other components

| Limit | Where it comes from |
| --- | --- |
| With the Kong gateway, `MetricsMissing` stays open for `supabase-envoy` | The alert expects Envoy's metrics. Remove the `supabase-envoy` job from `config/metrics/otel-collector.yaml` and the line with `absent(up{job="supabase-envoy"})` from `config/alerts/rules/stack.yaml` to close the alert. Supabase has marked the Kong override for removal in a future release, and Envoy is the default gateway |
| If you run Supabase without one of its services, for example without imgproxy, `MetricsMissing` stays open for that service | The alert expects all seven scrape jobs of `config/metrics/otel-collector.yaml`. Remove the job of that service from the file, and the line with the job's name from `config/alerts/rules/stack.yaml` |
| `postgres-exporter` logs `The extended queries.yaml config is DEPRECATED` when it starts | The connection and session alerts need the `--extend.query-path` option. The exporter marks this option as deprecated, and it still works in `v0.21.1`, the latest version. The exporter's built-in metrics do not report the age of a query or the sessions that block others |
| If Postgres has no free connection at the moment `postgres-exporter` starts, `MetricsMissing` fires for `supabase-postgres` instead of `ConnectionPressure` | The exporter needs one connection of its own. Once it has the connection, it keeps reporting while Postgres is full |
