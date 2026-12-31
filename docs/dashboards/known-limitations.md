# Dashboards known limitations

Charts that Supabase Studio has and these dashboards do not, and charts whose
numbers are worked out in a different way from Studio's, with the reason for
each.

## Things left out of the dashboards

Each row is something Supabase Studio shows, or a check that this stack could
make, that the dashboards cannot show.

| Item left out | Why it is not in the dashboards |
|---|---|
| CPU and memory usage | These need host and container metrics, which are not among the [metrics this stack collects](../metrics/README.md#what-gets-scraped) yet. |
| Free space on the disk | Studio's Disk Usage shows how full the disk is, which needs host metrics. The Overview shows only the size of the `postgres` database, in **Database size**. |
| Disk IO balance | This is the burst balance of the managed platform's disks. Self-hosted disks have no equivalent value. |
| Slow queries | A slow queries panel needs `pg_stat_statements` queries in postgres-exporter. Studio's **Query Performance** page, under Observability, lists slow queries on self-hosted Supabase as well. |
| Database in the **Service health** table | Studio builds this row from Postgres log events by severity, and the Overview reads only metrics. |
| 401 and 403 failures | The gateway's own totals group responses only by class, so 401 and 403 cannot be told apart from 404. |
<<<<<<< HEAD
| Sessions that block other sessions | The Overview has no panel for them. The [`BlockingSessions`](../alerts/README.md#blockingsessions) alert reports them, and Studio's **Database Connections** page, under Observability, shows them live on self-hosted Supabase as well. |
| Storage in **Targets down** | Storage pushes its metrics instead of being scraped, so it has no `up` series. The [`MetricsMissing`](../alerts/README.md#metricsmissing) alert reports a Storage that stops pushing. |
=======
| Sessions that block other sessions | postgres-exporter has no metric for blocking sessions. Studio's **Database Connections** page, under Observability, shows them live on self-hosted Supabase as well. |
| Storage in **Targets down** | Storage pushes its metrics instead of being scraped, so it has no `up` series and **Targets down** cannot show when Storage stops. |
>>>>>>> origin/main
| Auth Activity (Auth dashboard) | Studio counts distinct users from Auth's logs, and Auth's metrics have no user. |
| Sign-in types (Auth dashboard) | The sign-in type is the request's `grant_type` parameter, which neither Auth's metrics nor Envoy's metrics record, so **Sign In Attempts** cannot split password, PKCE, refresh token and ID token sign-ins the way Studio does. |
| Auth Errors by Code (Auth dashboard) | The error code is only in a response header, which neither Envoy's metrics nor Auth's metrics carry. The dashboard shows **Auth Errors by Route** instead. |
| Sign In and Sign Up Processing Time (Auth dashboard) | With Auth v2.199.0 (self-hosted 0.8.6), these charts are empty, because Auth labels every request `http_route="/*"`. Auth v2.200.0 fixes this. |
| Add filter (Auth dashboard) | Studio filters the Auth API Gateway charts with fields from its request logs. Envoy's metrics have no request path or other log fields, so the dashboard has no filter. |
| Provider filter (Auth dashboard) | Studio filters the Usage charts by sign-in provider from Auth's logs, and Auth's metrics have no provider. |
| Top routes (Auth dashboard) | Envoy's metrics have no request path, so the Auth API Gateway row cannot list the busiest, failing or slowest routes the way Studio does. |
| Top routes (Data API dashboard) | Envoy's metrics have no request path, so the Data API dashboard cannot list the busiest, failing or slowest routes the way Studio does. |
| Add filter (Data API dashboard) | Studio filters the charts with fields from its request logs. Envoy's metrics have no request path or other log fields, so the dashboard has no filter. |
| Requests by Geography (API Gateway dashboard) | Studio maps each request to its country from its request logs. Envoy's metrics carry no country. |
| Top routes (API Gateway dashboard) | Envoy's metrics have no request path, so the API Gateway dashboard cannot list the busiest, failing or slowest routes the way Studio does. |
| Memory, CPU, network and disk charts (Database dashboard) | Memory usage, Memory commitment, CPU usage, Network throughput, Disk IOPS and Disk throughput need host metrics, which are not among the [metrics this stack collects](../metrics/README.md#what-gets-scraped) yet, so the Database dashboard has none of these charts. |
| System and Disk Size in Disk Usage (Database dashboard) | The space the system uses and the size of the disk need host metrics. **Disk Usage** shows the databases and the WAL only. |
| Largest tables (Database dashboard) | Studio lists the largest tables with a SQL query, and postgres-exporter has no metric for the size of each table, so the Database dashboard has no Largest tables list. |
| Dedicated Pooler Client Connections (Database dashboard) | Supabase's compose file runs Supavisor and no dedicated PgBouncer, so the Database dashboard has no Dedicated Pooler Client Connections chart. |
| Request Caching (Storage dashboard) | Studio counts the requests that Supabase's CDN answers from its cache. A self-hosted stack has no CDN in front of Storage, so no request is answered from a cache, and Total Requests counts all of them. |
| Top routes and Top Cache Misses (Storage dashboard) | Envoy's metrics have no request path, so the Storage dashboard cannot list the busiest or slowest routes or the cache misses the way Studio does. |
| Add filter (Storage dashboard) | Studio filters the charts with fields from its request logs. Envoy's metrics have no request path or other log fields, so the dashboard has no filter. |
| Top routes (Realtime dashboard) | Envoy's metrics have no request path, so the Realtime API Gateway row cannot list the busiest, failing or slowest routes the way Studio does. |
| Add filter (Realtime dashboard) | Studio filters the Realtime API Gateway charts with fields from its request logs. Envoy's metrics have no request path or other log fields, so the dashboard has no filter. |
| Kong gateway | The Overview's **Service health** row and the API Gateway dashboard read Envoy's metrics, so they stay empty when you run the Kong override. Supabase has marked the Kong override for removal in a future release, and Envoy is the default gateway. |

## Numbers that differ from Studio's or from Supabase's detection checks

| Panel | What differs, and from what |
|---|---|
| Request counts and error rates | Studio counts every request in its logs. Envoy creates the counter for a status class the first time a service returns a response of that class. VictoriaMetrics counts the counter's first reading in `increase()` only when the reading is small compared with how fast the counter grows afterwards. For example, 9 responses before the first scrape are counted, but 15 are not when no more follow. `rate()` always needs two readings, so it never counts the first one. This can happen once for each service and status class after Envoy starts. |
| Response Speed on a Data API with little traffic | Response Speed uses `rate()` on Envoy's response time histogram, which needs two readings with new requests between them. A single burst of requests fills Total Requests but leaves Response Speed on "No requests". Steady traffic fills it. |
| API server errors (1h), Auth server errors (1h) | Supabase's detection check also asks for at least 20 errors and at least twice the rate of the hour before. A single panel cannot compare two hours, so the panels apply only the 1% rate and the 100-request minimum. |
| Longest open transaction | The panel measures from the start of the transaction. Supabase's detection check measures an active query from the start of the query. |
| Sign Ups (Auth dashboard) | Studio counts a sign-up when Auth records a confirmed new user, including users who sign up through an OAuth provider, SSO, an invite or the admin API. The panel counts successful requests to `/signup`, so with email confirmation on, which is the default, it also counts sign-ups that are never confirmed, and it leaves out the other ways of signing up. |
| Password Reset Requests (Auth dashboard) | Studio counts Auth's recovery events, which Auth records only for existing users, including magic links and one-time codes sent to them. The panel counts successful requests to `/recover`, which also include requests for an email address that has no account. |
| Total Requests and Response Errors (Auth dashboard) | Studio counts every request to an `/auth` path in the gateway's logs. The panels count only the requests that the gateway sends on to Auth, so requests the gateway rejected itself are not included. |
| Sign In Processing Time (Auth dashboard) | The panel times every successful request to `/token`, including token refreshes, which are faster than a password check, so its average is lower than Studio's. It shows percentiles where Studio shows the minimum and maximum. |
| Response Speed (Auth dashboard) | The panel does not count requests the gateway rejected itself, because they never reach Auth and so have no response time. |
| Network Traffic (Auth dashboard) | The panel counts every byte on the connection between the gateway and Auth, headers included. Studio's chart shows ingress only, as the sum of the `Content-Length` header of each request, so the panel's numbers are larger. |
| Email Rate Limit Hits (Auth dashboard) | Auth counts only the requests refused by its email sending limit for the whole server. Requests refused because an email went to the same address too recently return the same `429 over_email_send_rate_limit` error but are not counted, so they show up only as 429 responses in the status code panels, such as **Auth Errors by Route**. |
| Database Operation Time (Auth dashboard) | The histogram covers every call through Auth's database driver, including connecting, reading rows, transactions and session resets, so the panel is not the time of SQL statements alone. When at least 95% of calls finish within the first bucket, up to 5 ms, p95 reads just under 5 ms and does not show the real time. |
| Total Requests and Response Errors (Data API dashboard) | Studio counts every request to a `/rest` path in the gateway's logs. The panels count only the requests that the gateway sends on to PostgREST, so requests the gateway rejected itself are not included. |
| Total Requests and the other API charts (Data API dashboard) | Studio's Data API page counts requests to `/rest` paths. The charts also count GraphQL requests, because the gateway sends `/graphql/v1` to PostgREST. |
| Response Speed (Data API dashboard) | The panel does not count requests the gateway rejected itself, because they never reach PostgREST and so have no response time. |
| Network Traffic (Data API dashboard) | The panel counts every byte on the connection between the gateway and PostgREST, headers included. Studio's chart shows ingress only, as the sum of the `Content-Length` header of each request, so the panel's numbers are larger. |
| Response Speed (API Gateway dashboard) | The panel does not count requests the gateway rejected itself, because they never reach a service and so have no response time. Realtime's response time covers only its HTTP API requests, such as broadcasts sent over REST, because Envoy records no response time for WebSocket connections. |
| Network Traffic (API Gateway dashboard) | The panel counts every byte on the connections between the gateway and the services, headers included. Studio's chart shows ingress only, as the sum of the `Content-Length` header of each request, so the panel's numbers are larger. |
| Shared Pooler (Supavisor) client connections (Database dashboard) | Supavisor updates the count only while a client application is connected. After the last client of an application disconnects, the chart keeps showing that application's last count until Supavisor removes the pool's metrics. Supavisor stops a pool two minutes after the pool's last client disconnects, and removes the pool's metrics 30 to 60 minutes later. Studio's chart reads the same metric. |
| Locks (Database dashboard) | The metrics stack's own query to Postgres holds an AccessShareLock while it reads the locks, so that mode always shows at least 1. |
| Client Connection Errors (Database dashboard) | Supavisor creates the counter for an error code the first time that error happens after Supavisor starts. The bars never include the first reading of a new counter, and the legend total includes it only when the metrics store counts a counter's first reading, as **Request counts and error rates** above describes. |
| Response Speed (Storage dashboard) | Envoy measures until Storage's response is complete, so an upload or a download of a large file counts the whole transfer. |
| Network Traffic (Storage dashboard) | The panel counts every byte on the connection between the gateway and Storage, headers included. Studio's chart shows ingress only, as the sum of the `Content-Length` header of each request, so the panel's numbers are larger. |
| Response Time by Operation (Storage dashboard) | Storage creates the series for an operation the first time a request for it arrives after Storage starts, and pushes its metrics every 60 seconds, so a new operation's line appears after two pushes. |
| Total Requests and Response Errors (Realtime dashboard) | Studio counts every request to a `/realtime` path in the gateway's logs. The panels count only the requests that the gateway sends on to Realtime, so requests the gateway rejected itself, such as a request with a missing or wrong API key or a request to Realtime's blocked tenant API, are not included. |
| Response Speed (Realtime dashboard) | Envoy records no response time for WebSocket connections, so the panel covers only Realtime's HTTP API requests, such as broadcasts sent over REST. Requests the gateway rejected itself never reach Realtime, so they have no response time either. |
| Event, join and error counts (Realtime dashboard) | Realtime creates each counter the first time its event happens after Realtime starts, and each error counter the first time that error code happens. The bars never include the first reading of a new counter, and the legend total includes it only when the metrics store counts a counter's first reading, as **Request counts and error rates** above describes. |
| Message Payload Size, Broadcast From Database Replication Lag and the RLS Execution Time charts (Realtime dashboard) | Studio shows a median. Realtime records these values in buckets, such as 250 to 500 bytes or 10 to 25 milliseconds, so the median is estimated within a bucket. Each panel also shows an average, which is exact. |
| Broadcast From Database Replication Lag and the RLS Execution Time charts (Realtime dashboard) | Realtime keeps these values only per tenant and removes a tenant's metrics 10 to 40 minutes after its last client disconnects. When clients come back, each chart needs two readings before it shows values again. |
