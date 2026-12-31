# Dashboards and Supabase Studio

Each dashboard follows the layout, names and rules of a page in Supabase
Studio's Observability section, so that it looks familiar to people who know
Supabase's managed platform. Studio's
[reports](https://supabase.com/docs/guides/observability/reports) are part of
Supabase Cloud, where Studio builds them from the platform's logs and
infrastructure metrics. These dashboards build the same pages from the
metrics that a self-hosted stack exposes, so a few charts are worked out
differently or replaced. This page lists each difference and the reason for
it.

## Overview dashboard

Grafana loads the dashboard from `config/dashboards/overview.json` into the
**Supabase** folder. It reads only from the metrics store, so it works with
any Prometheus-compatible metrics backend.

### Needs attention

Studio's Overview has no row like this one. The panels in this row use the
conditions of Supabase's
[detection checks](https://supabase.com/docs/guides/observability/detecting),
plus two checks that matter when you run the stack yourself.

| Panel | Turns red when | Based on |
|---|---|---|
| Targets down | Any scrape target reports `up == 0` | Self-hosted operation |
| API server errors (1h) | 5xx responses are at least 1% of gateway responses | Detection check "Measure API and Auth server errors" |
| Auth server errors (1h) | 5xx responses are at least 1% of Auth responses | Detection check "Measure API and Auth server errors" |
| Connection pressure | Client connections reach 80% of `max_connections` | Detection check "Check connection pressure" |
| Longest open transaction | A transaction that is active or idle in transaction is 30 seconds old | Detection check "Find long-running sessions and blockers" |
| Inactive replication slots | A slot stays inactive for 5 minutes | Self-hosted operation |

The two error panels show a value only when the gateway or Auth answered at
least 100 requests in the last hour, the same minimum the detection check
uses. The rest of the detection check's conditions are not applied; see
[known-limitations.md](known-limitations.md).

### Database

| Studio | This dashboard | Metric |
|---|---|---|
| Peak Connections | Peak Connections | `pg_stat_activity_count{backend_type="client backend"}`, `pg_settings_max_connections` |
| Database Connections (Database report) | Database Connections, stacked by role | `pg_stat_activity_count` by `usename` |
| Disk Usage | Database size, for the `postgres` database only | `pg_database_size_bytes`. Studio shows how full the disk is. This panel shows only the size of the database, because the size of the disk needs host metrics. |
| CPU, Memory | Not shown | These need host and container metrics, which are not among the [metrics this stack collects](../metrics/README.md#what-gets-scraped) yet. |
| Disk IO balance | Not shown | This is the burst balance of the managed platform's disks. Self-hosted disks have no equivalent value. |
| Slow Queries | Not shown | A slow queries panel needs `pg_stat_statements` queries in postgres-exporter. Studio's **Query Performance** page, under Observability, lists slow queries on self-hosted Supabase as well. |

Database Connections names each role the way Studio does.

| Role | Shown as |
|---|---|
| `postgres` | Postgres |
| `authenticator` | PostgREST |
| `supabase_admin` | Reserved |
| `supabase_auth_admin` | Auth |
| `supabase_storage_admin` | Storage |
| Any other role | Other roles |

The row also has four panels that Studio's Overview does not have:
**Rollback ratio**, **Cache hit ratio**, **Deadlocks** and **Slot WAL
headroom**. Cache hit ratio has no fixed good value, so it is not colored.
Slot WAL headroom shows how much WAL can still be written before the
closest replication slot is invalidated. It has a value only when
`max_slot_wal_keep_size` is set to a limit, because Postgres reports no
headroom for a slot that may keep an unlimited amount of WAL. The panel reads
"No limit or no slots" when there are no slots or when the setting is `-1`.

### Service health

The table lists Studio's services in Studio's order, except Database, and
uses the same status rule.

| Status | Rule |
|---|---|
| Unknown | Fewer than 100 requests in the selected time range |
| Unhealthy | Errors are 1% of requests or more |
| Healthy | Anything else |

The data behind the table is different from Studio's.

- Studio counts log events per service by level. This dashboard counts
  responses at the gateway by status class. Errors are 5xx responses, and
  4xx responses show as warnings in the bar charts without counting as
  errors.
- **API Gateway** uses the gateway's own totals. These include requests the
  gateway rejects itself, such as a request with a missing or wrong API key.
  The other rows count the requests that the gateway sends on to that
  service, including the ones it answers with a 503 because it cannot reach
  the service.
- **Database** is not in the table. Studio builds its Database row from
  Postgres log events by severity, and this dashboard reads only metrics.
- The table adds a 95th percentile latency column, which Studio's Overview
  does not show.

The **API Gateway** bar chart and the table both link to the API Gateway
dashboard, keeping the selected time range.

## API Gateway dashboard

Grafana loads the dashboard from `config/dashboards/gateway.json`. It follows
the API Gateway page in Studio's Observability section and uses that page's
chart names. Studio builds the page from the gateway's request logs. This
dashboard reads the Envoy gateway's own metrics instead, so it works with any
Prometheus-compatible metrics backend.

### API Gateway

The first row has Studio's four charts for the whole gateway.

| Studio | This dashboard | Metric |
|---|---|---|
| Total Requests | Total Requests | `envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}` |
| Response Errors | Response Errors, split into 4xx and 5xx | `envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http"}` for status classes 4 and 5 |
| Response Speed | Response Speed, as an average and a 95th percentile | `envoy_cluster_upstream_rq_time_sum`, `envoy_cluster_upstream_rq_time_count` and `envoy_cluster_upstream_rq_time_bucket` for the five services |
| Network Traffic | Network Traffic, as ingress and egress | `envoy_cluster_upstream_cx_tx_bytes_total` for ingress and `envoy_cluster_upstream_cx_rx_bytes_total` for egress, for the five services |
| Requests by Geography | Not shown | Studio maps each request to its country from its request logs. Envoy's metrics carry no country. |
| Top routes under Total Requests, Response Errors and Response Speed | Not shown | Envoy's metrics have no request path. |

The metrics differ from Studio's logs in these ways.

- **Total Requests**, **Response Errors** and **Network Traffic** draw each
  bar as a rate per second, and the legend shows the total for the selected
  time range. Studio draws a count for each interval.
- **Total Requests** and **Response Errors** use the gateway's own totals,
  the same ones as the Overview's API Gateway row. They include requests the
  gateway answers itself, such as a 401 for a missing API key, and requests
  to Studio and pg-meta. The `admin` prefix is left out, because those
  requests are the metrics collector's own scrapes.
- **Response Speed** uses the time the services take. Studio shows the
  average time the origin takes to respond, and this panel shows the same
  average plus a 95th percentile. It reads the per-service times instead of
  the gateway's own time, because those are the times the origin takes.
  Requests the gateway rejects itself never reach a service, so they have no
  response time to count. Envoy records no response time for WebSocket
  connections, so Realtime's response time covers only its HTTP API requests,
  such as broadcasts sent over REST.
- **Network Traffic** counts the bytes on the connections between the
  gateway and the five services, headers included. Studio's chart shows
  ingress only, as the sum of the `Content-Length` header of each request, so
  the numbers here are larger. For egress, which is billed, Studio links to
  the organization's Usage page. A self-hosted stack has no Usage page, so
  this panel shows egress too, below the axis.

### By service

The second row repeats the four charts with one series for each service, in
the order and with the names the Overview uses. Like the first row, the
charts draw rates per second and show the totals in the legend.

| Panel | Metric |
|---|---|
| Total Requests by service | `envoy_cluster_upstream_rq_completed_total` |
| Response Errors by service | `envoy_cluster_upstream_rq_xx_total` for status classes 4 and 5 |
| Response Speed by service | `envoy_cluster_upstream_rq_time_sum` divided by `envoy_cluster_upstream_rq_time_count` |
| Network Traffic by service | `envoy_cluster_upstream_cx_tx_bytes_total` and `envoy_cluster_upstream_cx_rx_bytes_total` |

**Total Requests by service** reads
`envoy_cluster_upstream_rq_completed_total`, which counts every request for
a service that the gateway answered. When the gateway cannot reach a
service, it answers with a 503, and `envoy_cluster_upstream_rq_total` does
not count those requests. The `meta` and `studio` clusters are left out,
because Studio does not list them as services. Requests to those two
clusters, and the gateway's own 401 and 403 responses, are counted only in
Total Requests and Response Errors in the first row.

## Auth dashboard

Grafana loads the dashboard from `config/dashboards/auth.json`. It follows the
Auth page in Studio's Observability section and uses that page's chart names.
Studio builds that page from Auth's logs and the gateway's request logs. This
dashboard reads Auth's own metrics, which the metrics stack
[scrapes from Auth's metrics port](../metrics/README.md#what-gets-scraped),
and the Envoy gateway's metrics for the `auth` cluster, so it works with any
Prometheus-compatible metrics backend.

Auth's metrics count requests by endpoint, in `http_route`. Each chart below
counts the requests to the endpoint that does that job. Auth's logs record
each event with its type and its user, so Studio's user counts and its split
by sign-in type cannot be reproduced from metrics.

Every chart that counts requests, emails or bytes draws each bar as a rate
per second, and the legend shows the total for the selected time range.
Studio's charts draw a count for each interval.

### Usage

| Studio | This dashboard | Metric |
|---|---|---|
| Auth Activity | Not shown | Studio counts distinct users from Auth's logs, and Auth's metrics have no user. |
| Sign In Attempts by Type | Sign In Attempts, split into succeeded and failed | `http_status_codes_total{http_route="/token"}` |
| Sign Ups | Sign Ups | `http_status_codes_total{http_route="/signup"}` for 2xx status codes |
| Password Reset Requests | Password Reset Requests | `http_status_codes_total{http_route="/recover"}` for 2xx status codes |
| Provider filter | Not shown | Studio filters the Usage charts by sign-in provider from Auth's logs, and Auth's metrics have no provider. |

- **Sign In Attempts** counts every request to `/token`, the endpoint that
  handles every sign-in type. Studio splits successful sign-ins by type, such
  as password, PKCE, refresh token and ID token. The type is the request's
  `grant_type` parameter, which neither Auth's metrics nor Envoy's metrics
  record, so this chart shows the succeeded and failed requests instead.
- **Sign Ups** counts successful requests to `/signup`. Studio counts a
  sign-up when Auth records a confirmed new user. With email confirmation on,
  which is the default, that happens when the user opens the confirmation
  link, so this chart also counts sign-ups that are never confirmed. Studio
  also counts users who sign up through an OAuth provider, SSO, an invite or
  the admin API, which do not use `/signup`.
- **Password Reset Requests** counts successful requests to `/recover`. Auth
  answers 200 for an email address that has no account too, so those
  requests are counted. Studio counts Auth's recovery events, which Auth
  records only for existing users, including magic links and one-time codes
  sent to them.

### Monitoring

| Studio | This dashboard | Metric |
|---|---|---|
| API Gateway Auth Errors | API Gateway Auth Errors, with one series for each status code | `envoy_cluster_upstream_rq_total{envoy_cluster_name="auth"}` for status codes 400 to 599 |
| Auth Errors by Code | Auth Errors by Route, with one series for each Auth endpoint | `http_status_codes_total` for status codes 400 to 599, by `http_route` |
| Status Code filter | Not shown | **API Gateway Auth Errors** already shows one series for each status code. |

Studio reads the error code, such as `invalid_credentials`, from the
`x_sb_error_code` response header. Neither Envoy's metrics nor Auth's metrics
carry it, so **Auth Errors by Route** shows which endpoint failed instead.

Studio's **API Gateway Auth Errors** reads the gateway's request logs, so it
also counts the 401 and 403 responses that the gateway returns itself when an
API key is missing or wrong. Those requests never reach Auth, so this
dashboard's **API Gateway Auth Errors** does not count them.

### Performance

| Studio | This dashboard | Metric |
|---|---|---|
| Sign In Processing Time, Sign In Processing Time Percentiles | Sign In Processing Time, as an average and the 50th, 95th and 99th percentiles | `http_server_request_duration_seconds{http_route="/token"}` for 2xx status codes |
| Sign Up Processing Time, Sign Up Processing Time Percentiles | Sign Up Processing Time, as an average and the 50th, 95th and 99th percentiles | `http_server_request_duration_seconds{http_route="/signup"}` for 2xx status codes |

- Studio shows the minimum and the maximum next to the average, and the
  percentiles in a second chart. A histogram keeps no minimum or maximum, so
  this dashboard shows the average and the percentiles in one chart.
- The percentiles are estimated inside the histogram's buckets, which Auth
  sets at 5, 10, 25, 50, 75, 100, 250 and 500 milliseconds and up.
- **Sign In Processing Time** includes token refreshes. A refresh does not
  check a password, so it is much faster than a sign-in, and the average is
  lower than Studio's when clients refresh their sessions often.
- The first requests after Auth starts, or after a route first returns a new
  status code, do not appear in these charts until more requests follow,
  because a rate needs two readings of the counter.

### Auth API Gateway

The fourth row has Studio's four charts for the requests that the gateway sends
on to Auth.

| Studio | This dashboard | Metric |
|---|---|---|
| Total Requests | Total Requests | `envoy_cluster_upstream_rq_completed_total{envoy_cluster_name="auth"}` |
| Response Errors | Response Errors, split into 4xx and 5xx | `envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="auth"}` for status classes 4 and 5 |
| Response Speed | Response Speed, as an average and a 95th percentile | `envoy_cluster_upstream_rq_time_sum`, `envoy_cluster_upstream_rq_time_count` and `envoy_cluster_upstream_rq_time_bucket` for `auth` |
| Network Traffic | Network Traffic, as ingress and egress | `envoy_cluster_upstream_cx_tx_bytes_total` for ingress and `envoy_cluster_upstream_cx_rx_bytes_total` for egress, for `auth` |
| Top routes under Total Requests, Response Errors and Response Speed | Not shown | Envoy's metrics have no request path. |
| Add filter | Not shown | Studio filters with fields from its request logs, and Envoy's metrics have no request path or other log fields. |

**Total Requests** reads `envoy_cluster_upstream_rq_completed_total`, which
counts every request for Auth that the gateway answered. When the gateway
cannot reach Auth, it answers with a 503, and `envoy_cluster_upstream_rq_total`
does not count those requests.

The numbers differ from Studio's in these ways.

- **Total Requests** and **Response Errors** count the requests that the
  gateway sends on to Auth, including the ones it answers with a 503 because it
  cannot reach Auth. Studio counts every request to an `/auth` path in the
  gateway's logs, which also includes the requests that the gateway rejects
  itself.
- **Response Speed** shows the average that Studio shows, plus a 95th
  percentile. Requests the gateway rejects itself never reach Auth, so they
  have no response time to count.
- **Network Traffic** counts the bytes on the connection between the gateway
  and Auth, headers included. Studio's chart shows ingress only, as the sum
  of the `Content-Length` header of each request, so the numbers here are
  larger. For egress, which is billed, Studio links to the organization's
  Usage page. A self-hosted stack has no Usage page, so this panel shows
  egress too, below the axis.

### Auth server

The last row has no counterpart on Studio's Auth page. It reads Auth's own
metrics.

| Panel | Metric |
|---|---|
| Emails | `global_auth_email_send_operations_total` and `global_auth_email_send_errors_total` |
| Email Rate Limit Hits | `gotrue_email_rate_limit_counter_total`, by `path` |
| Database Operation Time | `db_sql_latency_milliseconds_sum`, `db_sql_latency_milliseconds_count` and `db_sql_latency_milliseconds_bucket` |

- **Emails** counts attempts. A failed email is in both Attempted and Failed,
  so the number of emails that went out is Attempted minus Failed.
- Auth's connection gauges show only the connections that are open at the
  moment Auth is scraped, so they say little about load. The dashboard shows
  how long database calls take instead.

## Data API dashboard

Grafana loads the dashboard from `config/dashboards/rest.json`. It follows the
Data API page in Studio's Observability section and uses that page's chart
names. Studio builds that page from the gateway's request logs. This dashboard
reads the Envoy gateway's own metrics for the `rest` cluster instead, so it
works with any Prometheus-compatible metrics backend.

Every chart that counts requests, bytes or schema cache loads draws each bar
as a rate per second, and the legend shows the total for the selected time
range. Studio's charts draw a count for each interval. Pool Waiting and
Timeouts draws timeouts as a rate per second, on its right axis.

### Data API

The first row has Studio's four charts for the requests that the gateway sends
on to PostgREST.

| Studio | This dashboard | Metric |
|---|---|---|
| Total Requests | Total Requests | `envoy_cluster_upstream_rq_completed_total{envoy_cluster_name="rest"}` |
| Response Errors | Response Errors, split into 4xx and 5xx | `envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="rest"}` for status classes 4 and 5 |
| Response Speed | Response Speed, as an average and a 95th percentile | `envoy_cluster_upstream_rq_time_sum`, `envoy_cluster_upstream_rq_time_count` and `envoy_cluster_upstream_rq_time_bucket` for `rest` |
| Network Traffic | Network Traffic, as ingress and egress | `envoy_cluster_upstream_cx_tx_bytes_total` for ingress and `envoy_cluster_upstream_cx_rx_bytes_total` for egress, for `rest` |
| Top routes under Total Requests, Response Errors and Response Speed | Not shown | Envoy's metrics have no request path. |
| Add filter | Not shown | Studio filters with fields from its request logs, and Envoy's metrics have no request path or other log fields. |

**Total Requests** reads `envoy_cluster_upstream_rq_completed_total`, which
counts every request for PostgREST that the gateway answered. When the gateway
cannot reach PostgREST, it answers with a 503, and
`envoy_cluster_upstream_rq_total` does not count those requests.

The numbers differ from Studio's in these ways.

- **Total Requests** and **Response Errors** count the requests that the
  gateway sends on to PostgREST, including the ones it answers with a 503
  because it cannot reach PostgREST. Studio counts every request to a `/rest`
  path in the gateway's logs, which also includes the requests that the gateway
  rejects itself.
- **Total Requests** and the other charts include GraphQL requests. The
  gateway sends `/graphql/v1` to PostgREST, so Envoy counts those requests in
  the `rest` cluster. Studio's Data API page counts requests to `/rest`
  paths. GraphQL is off by default on new installs, because `pg_graphql` is
  disabled.
- **Response Speed** shows the average that Studio shows, plus a 95th
  percentile. Requests the gateway rejects itself never reach PostgREST, so
  they have no response time to count.
- **Network Traffic** counts the bytes on the connection between the gateway
  and PostgREST, headers included. Studio's chart shows ingress only, as the
  sum of the `Content-Length` header of each request, so the numbers here are
  larger. For egress, which is billed, Studio links to the organization's
  Usage page. A self-hosted stack has no Usage page, so this panel shows
  egress too, below the axis.

### PostgREST

The second row has no counterpart on Studio's Data API page. It reads
PostgREST's own metrics, which the metrics stack
[scrapes from PostgREST's admin port](../metrics/README.md#what-gets-scraped).
These metrics cover PostgREST's connection pool and caches, not single
requests, so the first row reads Envoy's metrics instead.

| Panel | Metric |
|---|---|
| Pool Connections | `pgrst_db_pool_max` and `pgrst_db_pool_available` |
| Pool Waiting and Timeouts | `pgrst_db_pool_waiting` and `pgrst_db_pool_timeouts_total` |
| Schema Cache Loads | `pgrst_schema_cache_loads_total`, by `status` |
| JWT Cache Hit Ratio | `pgrst_jwt_cache_hits_total` divided by `pgrst_jwt_cache_requests_total` |

## Database dashboard

Grafana loads the dashboard from `config/dashboards/database.json`. It follows
the Database page in Studio's Observability section and uses that page's chart
names. Studio builds that page from the platform's host metrics and from
Postgres. This dashboard reads postgres-exporter's metrics and Supavisor's own
metrics, which the metrics stack
[scrapes](../metrics/README.md#what-gets-scraped), so it works with any
Prometheus-compatible metrics backend.

### Database

| Studio | This dashboard | Metric |
|---|---|---|
| Database Connections | Database Connections, stacked by role, the same chart as on the Overview | `pg_stat_activity_count` by `usename`, and `pg_settings_max_connections` |
| Shared Pooler (Supavisor) client connections | Shared Pooler (Supavisor) client connections | `supavisor_connections_active` |
| Disk Usage | Disk Usage, for the databases and the WAL | `pg_database_size_bytes` and `pg_wal_size_bytes` |
| Database Size | Database Size, for each database | `pg_database_size_bytes` |
| Memory usage, Memory commitment, CPU usage, Network throughput, Disk IOPS and Disk throughput | Not shown | These need host metrics, which are not among the [metrics this stack collects](../metrics/README.md#what-gets-scraped) yet. |
| Disk IO Burst Balance | Not shown | This is the burst balance of the managed platform's disks. Self-hosted disks have no equivalent value. |
| Dedicated Pooler Client Connections | Not shown | Supabase's compose file runs Supavisor and no dedicated PgBouncer. |
| Replication lag | Not shown | This is the lag of the managed platform's read replicas. A self-hosted stack has none. |

- **Shared Pooler (Supavisor) client connections** reads the metric that
  Studio reads. Supavisor updates it only while a client application is
  connected. After the last client of an application disconnects, the chart
  keeps showing that application's last count until Supavisor removes the
  pool's metrics. Supavisor stops a pool two minutes after the pool's last
  client disconnects, and removes the pool's metrics 30 to 60 minutes later.
- **Disk Usage** stacks the size of every database and the size of the WAL.
  Studio also shows the space the system uses and the size of the disk, which
  need host metrics.
- **Database Size** shows the size of each database over time, without the
  template databases. Studio shows the space used, the size of the disk and
  the largest tables, from a SQL query.

### Postgres

The second row has no counterpart on Studio's Database page. It reads
postgres-exporter's metrics for the `postgres` database, the database your
project uses, the same way the Overview's Database row does.

| Panel | Metric |
|---|---|
| Transactions | `pg_stat_database_xact_commit_total` and `pg_stat_database_xact_rollback_total` |
| Rows | `pg_stat_database_tup_fetched_total`, `pg_stat_database_tup_inserted_total`, `pg_stat_database_tup_updated_total` and `pg_stat_database_tup_deleted_total` |
| Cache Hit Ratio | `pg_stat_database_blks_hit_total` and `pg_stat_database_blks_read_total` |
| Temporary Files | `pg_stat_database_temp_bytes_total` |
| Deadlocks | `pg_stat_database_deadlocks_total` |
| Locks | `pg_locks_count`, by `mode` |

### Supavisor

The last row has no counterpart on Studio's Database page. It reads
Supavisor's own metrics.

| Panel | Metric |
|---|---|
| Client Connection Errors | `supavisor_client_errors_total`, by `code` |
| Query Duration | `supavisor_client_query_duration_bucket`, `supavisor_client_query_duration_sum` and `supavisor_client_query_duration_count` |

Supabase's own services connect to Postgres directly, not through Supavisor.
Supavisor serves the clients that connect to the ports Supabase's compose file
publishes for it, `POSTGRES_PORT` for session mode and
`POOLER_PROXY_PORT_TRANSACTION` for transaction mode, so the Supavisor charts
show data only when your own clients connect through those ports.

## Storage dashboard

Grafana loads the dashboard from `config/dashboards/storage.json`. It follows
the Storage page in Studio's Observability section and uses that page's chart
names. Studio builds that page from the gateway's request logs. This dashboard
reads the Envoy gateway's own metrics for the `storage` cluster, and Storage's
own metrics, which Storage
[pushes to the metrics stack](../metrics/README.md#what-gets-scraped), so it
works with any Prometheus-compatible metrics backend.

Every chart that counts requests or bytes draws each bar as a rate per second,
and the legend shows the total for the selected time range. Studio's charts
draw a count for each interval.

### Storage

The first row has Studio's three charts for the requests that the gateway sends
on to Storage, and Response Errors, which Studio's Storage page does not show.

| Studio | This dashboard | Metric |
|---|---|---|
| Total Requests | Total Requests | `envoy_cluster_upstream_rq_completed_total{envoy_cluster_name="storage"}` |
| Response Speed | Response Speed, as an average and a 95th percentile | `envoy_cluster_upstream_rq_time_sum`, `envoy_cluster_upstream_rq_time_count` and `envoy_cluster_upstream_rq_time_bucket` for `storage` |
| Network Traffic | Network Traffic, as ingress and egress | `envoy_cluster_upstream_cx_tx_bytes_total` for ingress and `envoy_cluster_upstream_cx_rx_bytes_total` for egress, for `storage` |
| Request Caching | Not shown | Studio counts the requests that Supabase's CDN answers from its cache. A self-hosted stack has no CDN in front of Storage, so no request is answered from a cache, and Total Requests counts all of them. |
| Top routes under Total Requests and Response Speed, and Top Cache Misses | Not shown | Envoy's metrics have no request path. |
| Add filter | Not shown | Studio filters with fields from its request logs, and Envoy's metrics have no request path or other log fields. |

**Response Errors** reads
`envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="storage"}` for status
classes 4 and 5, split into 4xx and 5xx.

**Total Requests** reads `envoy_cluster_upstream_rq_completed_total`, which
counts every request for Storage that the gateway answered. When the gateway
cannot reach Storage, it answers with a 503, and
`envoy_cluster_upstream_rq_total` does not count those requests.

The gateway does not check API keys on `/storage/v1` paths and passes every
request on to Storage, which checks the key itself, so the charts also count
requests with a missing or wrong key.

The numbers differ from Studio's in these ways.

- **Response Speed** shows the average that Studio shows, plus a 95th
  percentile. Envoy measures until Storage's response is complete, so an
  upload or a download of a large file counts the whole transfer.
- **Network Traffic** counts the bytes on the connection between the gateway
  and Storage, headers included. Studio's chart shows ingress only, as the sum
  of the `Content-Length` header of each request, so the numbers here are
  larger. For egress, which is billed, Studio links to the organization's
  Usage page. A self-hosted stack has no Usage page, so this panel shows
  egress too, below the axis.

Storage also counts request and response bytes itself, from the
`Content-Length` header, in `http_request_size_bytes_total` and
`http_response_size_bytes_total`. Storage creates a series in those counters
for each combination of method, operation and status code the first time that
combination happens, and the bytes in the first push of a new series are not
counted. Envoy's counters exist from the moment Envoy starts, so **Network
Traffic** reads those.

### Storage server

The second row has no counterpart on Studio's Storage page. It reads Storage's
own metrics.

| Panel | Metric |
|---|---|
| Response Time by Operation | `http_request_duration_seconds_sum` divided by `http_request_duration_seconds_count`, by `operation` |
| Database Query Time | `database_query_performance_seconds_sum`, `database_query_performance_seconds_count` and `database_query_performance_seconds_bucket` |
| Database Connections | `db_connections` and `db_connections_in_use` |

- Storage pushes its metrics every 60 seconds with `job="storage_api"`. Names
  such as `http_request_duration_seconds` are generic, so every query filters
  on that job.
- Storage leaves its health and metrics endpoints out of
  `http_request_duration_seconds`.
- **Response Time by Operation** measures the time inside Storage, so it shows
  which operation is slow when **Response Speed** rises. An operation needs two
  pushes before its line appears.

## Realtime dashboard

Grafana loads the dashboard from `config/dashboards/realtime.json`. It follows
the Realtime page in Studio's Observability section and uses that page's chart
names. Studio builds the first row from Realtime's metrics and the Realtime API
Gateway row from the gateway's request logs. This dashboard reads Realtime's
own metrics, which the metrics stack
[scrapes from Realtime's metrics endpoint](../metrics/README.md#what-gets-scraped),
and the Envoy gateway's metrics for the `realtime` cluster, so it works with any
Prometheus-compatible metrics backend.

Every chart that counts events, joins, requests, errors or bytes draws each bar
as a rate per second, and the legend shows the total for the selected time
range. Studio's charts draw a count for each interval.

### Realtime

| Studio | This dashboard | Metric |
|---|---|---|
| Connected Clients | Connected Clients | `realtime_connections_global_connected` |
| Broadcast Events | Broadcast Events | `realtime_channel_global_events_total` |
| Presence Events | Presence Events | `realtime_channel_global_presence_events_total` |
| Postgres Changes Events | Postgres Changes Events | `realtime_channel_global_db_events_total` |
| Rate of Channel Joins | Rate of Channel Joins | `realtime_channel_global_joins_total` |
| Message Payload Size | Message Payload Size, as a median and an average | `realtime_payload_size_bucket`, `realtime_payload_size_sum` and `realtime_payload_size_count` |
| Broadcast From Database Replication Lag | Broadcast From Database Replication Lag, as a median and an average | `realtime_tenants_broadcast_from_database_latency_committed_at_bucket`, `_sum` and `_count` |
| (Read) Private Channel Subscription RLS Execution Time | (Read) Private Channel Subscription RLS Execution Time, as a median and an average | `realtime_tenants_read_authorization_check_bucket`, `_sum` and `_count` |
| (Write) Private Channel Subscription RLS Execution Time | (Write) Private Channel Subscription RLS Execution Time, as a median and an average | `realtime_tenants_write_authorization_check_bucket`, `_sum` and `_count` |

Realtime keeps most of these counts twice: once for each tenant, in metrics
with a `tenant` label, and once for the whole server, in metrics with `global`
in their names. Realtime removes a tenant's metrics 10 to 40
minutes after the tenant's last client disconnects, and a removed counter
starts again from zero, so the charts read the whole-server metrics wherever
Realtime has them. A self-hosted stack runs one tenant, so both give the same
numbers.

- **Broadcast Events** counts each message a client sends and each copy
  Realtime delivers to a subscriber, which is the count Realtime checks against
  its limit on events per second. **Presence Events** and **Postgres Changes
  Events** count the same way for their own limits.
- **Message Payload Size** shows the median that Studio shows, plus an
  average. Realtime sorts sizes into buckets, the smallest of which holds every
  size up to 250 bytes, so the median is estimated within a bucket. The average
  comes from the exact sum of the sizes, so it is exact.
- **Broadcast From Database Replication Lag** and the two **RLS Execution
  Time** charts read the tenant metrics, because Realtime has no whole-server
  metric for them. After Realtime removes the tenant's metrics, each chart
  needs two readings before it shows values again. Like **Message Payload
  Size**, each chart shows the median that Studio shows, plus an average.

### Realtime API Gateway

The second row has Studio's three charts for the requests that the gateway
sends on to Realtime.
Studio's Realtime page leaves out Network Traffic, so this row does too.

| Studio | This dashboard | Metric |
|---|---|---|
| Total Requests | Total Requests | `envoy_cluster_upstream_rq_completed_total{envoy_cluster_name="realtime"}` |
| Response Errors | Response Errors, split into 4xx and 5xx | `envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="realtime"}` for status classes 4 and 5 |
| Response Speed | Response Speed, as an average and a 95th percentile | `envoy_cluster_upstream_rq_time_sum`, `envoy_cluster_upstream_rq_time_count` and `envoy_cluster_upstream_rq_time_bucket` for `realtime` |
| Top routes under Total Requests, Response Errors and Response Speed | Not shown | Envoy's metrics have no request path. |
| Add filter | Not shown | Studio filters with fields from its request logs, and Envoy's metrics have no request path or other log fields. |

**Total Requests** reads `envoy_cluster_upstream_rq_completed_total`, which
counts every request for Realtime that the gateway answered. When the gateway
cannot reach Realtime, it answers with a 503, and
`envoy_cluster_upstream_rq_total` does not count those requests.

The numbers differ from Studio's in these ways.

- **Total Requests** and **Response Errors** count the requests that the
  gateway sends on to Realtime, including the ones it answers with a 503
  because it cannot reach Realtime. Studio counts every request to a
  `/realtime` path in the gateway's logs, which also includes the requests that
  the gateway rejects itself, such as a request with a missing or wrong API key
  or a request to Realtime's tenant API, which the gateway blocks.
- **Total Requests** counts each WebSocket connection once, when the client
  opens it.
- **Response Speed** shows the average that Studio shows, plus a 95th
  percentile. Envoy records no response time for WebSocket connections, so the
  chart covers only Realtime's HTTP API requests, such as broadcasts sent over
  REST.

### Realtime server

The last row has no counterpart on Studio's Realtime page. It reads Realtime's
own metrics.

| Panel | Metric |
|---|---|
| Channel Join Errors | `realtime_channel_global_error_total`, by `code` |
| WebSocket Traffic | `realtime_channel_global_input_bytes_total` for ingress and `realtime_channel_global_output_bytes_total` for egress |

- **Channel Join Errors** shows the error codes that Realtime returns when a
  client cannot join a channel. Supabase's
  [Realtime error codes](https://supabase.com/docs/guides/realtime/error_codes)
  page explains each code. Realtime logs an expired or invalid token as a
  warning, not an error, so those joins are not counted.
- **WebSocket Traffic** counts the bytes on the WebSocket connections between
  the clients and Realtime, including the WebSocket framing.

## Known limitations

See [known-limitations.md](known-limitations.md).
