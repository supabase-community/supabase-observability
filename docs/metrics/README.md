# Metrics

The OpenTelemetry Collector scrapes each Supabase service's own metrics
endpoint, receives the metrics Storage pushes to it, and writes everything
to the metrics store - VictoriaMetrics by default.

```
                        scrape (pull)
supabase-auth       ─────────────────┐
supabase-rest       ─────────────────┤
supabase-imgproxy   ─────────────────┤
supabase-envoy      ─────────────────┤
supabase-pooler     ─────────────────┼──►  otel-collector  ──►  metrics store
realtime-dev...     ─────────────────┤           ▲
postgres-exporter   ─────────────────┘           │
        ▲ SQL                                    │
supabase-db                                      │
                                                 │
supabase-storage    ───── OTLP push (gRPC) ──────┘
```

Unlike logs, metrics needs a change on Supabase's side. Several of these
endpoints are off by default or listen only inside their own container, so
two override files have to be layered onto Supabase's own containers - see
[Enable metrics on Supabase's side](#enable-metrics-on-supabases-side).

## Terms

| Term | Here |
| --- | --- |
| Collector | `otel-collector`, the OpenTelemetry Collector. Scrapes services, receives Storage's push, and forwards everything to the store |
| Store | Where metrics are kept and queried. VictoriaMetrics by default, set by `BACKEND_METRICS` |
| `postgres-exporter` | A small container that gives Postgres a metrics endpoint for the collector to scrape |
| Exporter, in the collector's config | The part of the collector that writes to the store, set in each backend's [`otel-collector-exporter.yaml`](../../config/metrics/backends/victoriametrics/otel-collector-exporter.yaml) |
| Scrape, push | The collector pulls from most services; Storage sends its metrics instead |

## Setup at a glance

Setup happens in two directories: this repo, and your Supabase `docker/`
directory (`$SUPABASE_DIR`). The order matters: step 3 signs a token with the
value step 2 adds.

| # | Where | Do | What happens |
| --- | --- | --- | --- |
| 1 | this repo | [Configure](#configure) `.env`: metrics block present | Names the store (`BACKEND_METRICS`) and its retention |
| 2 | `$SUPABASE_DIR` | [Add](#add-a-metrics-secret-to-supabases-env) `METRICS_JWT_SECRET` to `.env` | Nothing yet. It's the secret Realtime and Supavisor will check the scrape token against |
| 3 | this repo | [`make up-metrics`](#start) | Reads `METRICS_JWT_SECRET` from Supabase's `.env` (without changing it) and signs a token with it for `jwt`, sets up a `postgres_exporter` role in `supabase-db` and writes its connection string to `.metrics-secrets.env`, and starts the collector, `postgres-exporter`, and the metrics store |
| 4 | `$SUPABASE_DIR` | [Append](#enable-metrics-on-supabases-side) `overrides/metrics.yml` and `overrides/metrics-envoy.yml` to `COMPOSE_FILE` in `.env` | Nothing yet. Supabase's containers only pick this up when they're recreated |
| 5 | `$SUPABASE_DIR` | `sh run.sh recreate` | Supabase's containers come back with their metrics endpoints on, and Realtime and Supavisor with the new secret. Expect a short outage |
| 6 | anywhere | [Confirm it works](#confirm-it-works) | 8 jobs at `up = 1`, and Storage series arriving |

## Configure

In `.env`, copied from [`.env.example`](../../.env.example):

| Variable | Values | Default |
| --- | --- | --- |
| `SUPABASE_DIR` | Absolute path to your Supabase `docker/` directory | required, see [../README.md](../README.md) |
| `BACKEND_METRICS` | A folder name in `config/metrics/backends/`: `victoriametrics` | `victoriametrics` |
| `METRICS_RETENTION_PERIOD` | e.g. `90d` | `90d` |

## Add a metrics secret to Supabase's `.env`

Realtime and Supavisor answer `/metrics` only to a request with a JWT signed
with their `METRICS_JWT_SECRET`. Supabase's compose sets that to `JWT_SECRET`;
`overrides/metrics.yml` replaces it with a value of its own, so the scrape
token isn't signed with the secret your API keys use. Add the value to
**Supabase's** `.env`:

```bash
printf '\nMETRICS_JWT_SECRET=%s\n' "$(openssl rand -base64 30)" >> "$SUPABASE_DIR/.env"
```

This appends one line and leaves the rest of the file as it is. Add it
before `make up-metrics`, which signs the token with it. If the line is
missing or empty, the override falls back to `JWT_SECRET`, and the scrape
works the same way with that value as the secret.

## How the secrets are generated

`make up-metrics` runs this for you - nothing to do here during setup:

```bash
scripts/generate-metrics-secrets.sh
```

```
$SUPABASE_DIR/.env              supabase-observability/          read by
──────────────────              ───────────────────────          ───────
METRICS_JWT_SECRET ─ signs ───► jwt                   (644) ───► otel-collector
(else JWT_SECRET)                                                Bearer token for Supavisor, Realtime

supabase-db
───────────
postgres_exporter ─ password ─► .metrics-secrets.env  (600) ───► postgres-exporter
(pg_monitor only)                                                DATA_SOURCE_NAME
```

Both files are gitignored and overwritten on every run. The signing secret
always comes from Supabase's own `.env`, never this project's, so it has
one source. The database password comes from no `.env`: each run creates
the `postgres_exporter` role if it's missing, gives it a new random
password, and writes that only to `.metrics-secrets.env`. `jwt` is `644`
rather than `600` because the collector runs as uid `10001` and has to
read it.

Only relevant later, if something changes after setup:

| When | Then |
| --- | --- |
| `METRICS_JWT_SECRET` (or `JWT_SECRET`, if the first isn't set) changes | `sh run.sh recreate` in `$SUPABASE_DIR`, so Realtime and Supavisor take the new value; `make up-metrics` (regenerates `jwt`), then `docker compose -f docker-compose.o11y-metrics.yml up -d --force-recreate otel-collector` |
| `supabase-db`'s data is reset, so the `postgres_exporter` role is gone | `make up-metrics`. It creates the role again, and Compose recreates `postgres-exporter` on its own because the connection string changed |

Running `scripts/generate-metrics-secrets.sh` on its own changes the role's
password while the running `postgres-exporter` still has the old one. Use
`make up-metrics`, or follow the script with `docker compose -f docker-compose.o11y-metrics.yml up -d postgres-exporter`.

## Start

```bash
make up-metrics
```

Without `make`:

```bash
scripts/generate-metrics-secrets.sh
docker compose -f docker-compose.o11y-metrics.yml up -d
```

| Container | Does |
| --- | --- |
| `supabase-observability-otel-collector` | Scrapes and receives metrics, writes them to the metrics store |
| `supabase-observability-postgres-exporter` | Serves Postgres statistics as a metrics endpoint |
| `supabase-observability-victoriametrics` | Stores metrics |

This binds one port on localhost: `8428` for VictoriaMetrics. The collector
and `postgres-exporter` join Supabase's `supabase_default` network to reach
its containers; neither is published to the host. `supabase_default` is the
network name that follows from `name: supabase` in Supabase's own
`docker-compose.yml`. If you run Supabase under a different project name
(`COMPOSE_PROJECT_NAME` or `docker compose -p`), its network name changes
with it.

These containers run as the Compose project
`supabase-observability-metrics`, separate from Supabase's and from the
log pipeline's.

## Enable metrics on Supabase's side

An override file is a Compose file that adds or changes settings on
services Supabase's own `docker-compose.yml` already defines, without
editing that file. Register this project's two override files in
`COMPOSE_FILE` in
**Supabase's** `.env`, as absolute paths. See what's there now:

```bash
cd "$SUPABASE_DIR"
sh run.sh config
```

Keep every entry already listed and append the two files:

```bash
# $SUPABASE_DIR/.env
COMPOSE_FILE=docker-compose.yml:/home/you/supabase-observability/overrides/metrics.yml:/home/you/supabase-observability/overrides/metrics-envoy.yml
```

`metrics-envoy.yml` is for Envoy, the default gateway. If you run Kong,
leave it out - see [Known limitations](known-limitations.md).

Then recreate the Supabase stack:

```bash
sh run.sh recreate
```

This runs `docker compose down` and then `up -d --wait`, so expect a short
outage while every container comes back.

Check the overrides reached the containers:

```bash
docker inspect supabase-rest --format '{{range .Config.Env}}{{println .}}{{end}}' | grep PGRST_ADMIN_SERVER_HOST
docker inspect supabase-envoy --format '{{json .Config.Cmd}}'
```

`PGRST_ADMIN_SERVER_HOST=0.0.0.0`, and Envoy's command contains both
`--config-yaml` and `--log-level`.

### Why `COMPOSE_FILE`, not `-f` by hand

A container keeps only the Compose files passed to the command that last
created it. Every way a Supabase container gets recreated reads
`COMPOSE_FILE`:

```
recreated by                           Compose files it gets
────────────                           ─────────────────────
sh run.sh start / recreate             COMPOSE_FILE
docker compose up -d  (in docker/)     COMPOSE_FILE
a Supabase upgrade                     COMPOSE_FILE
scripts/set-log-levels.sh              COMPOSE_FILE + overrides/log-levels*.yml
scripts/verify-logs.sh                 COMPOSE_FILE + overrides/log-levels.yml
```

Pass the overrides once with `-f` instead, and the next recreate through
any row above drops them. Nothing errors - the job's `up` just goes to `0`.
Registered in `COMPOSE_FILE`, every row includes them.

**Moving or deleting this repo breaks Supabase's own commands** while the
paths are registered. Compose stops with an error on any `COMPOSE_FILE`
entry it can't find, so remove the two entries first - see
[Stopping and removing](#stopping-and-removing).

**This project's stack being down doesn't affect Supabase.** Storage keeps
running normally with the collector stopped, including across a Storage
restart, so the overrides can stay registered whether or not this stack is
up.

## Edge Functions metrics

The `supabase-edge-functions` job requires a self-hosted Supabase deployment
whose Functions main worker serves `/_internal/metrics`. If the collector
was already running when you updated this repo, recreate it to load the
updated configuration.

```bash
docker compose -f docker-compose.o11y-metrics.yml up -d --force-recreate otel-collector
```

The collector already joins `supabase_default`, so it scrapes
`http://functions:9000/_internal/metrics` directly over Docker. The job uses
a 30-second interval and a five-second timeout.

The query returns `1` when the scrape succeeds.

```bash
curl -fsSG http://localhost:8428/api/v1/query \
  --data-urlencode 'query=up{job="supabase-edge-functions"}' \
  | jq -r '.data.result[0].value[1]'
```

Query `edge_functions_in_flight_requests{service="supabase-edge-functions"}`
to see outstanding requests at the runtime. The job also collects request
and worker counters, active workers, and main and event worker heap gauges.
Use gateway metrics for HTTP status and latency.

## Confirm it works

Allow time for the first scrapes to reach VictoriaMetrics. Most jobs use
Prometheus' one-minute
[`scrape_interval`](https://prometheus.io/docs/prometheus/latest/configuration/configuration/).
[Edge Functions](#edge-functions-metrics) scrapes every 30 seconds.

```bash
curl -sG http://localhost:8428/api/v1/query \
  --data-urlencode 'query=up' \
  | jq -r '.data.result[] | "\(.metric.job)  \(.value[1])"' | sort
```

The eight default jobs should each report `1`.

| `job` | Target |
| --- | --- |
| `supabase-auth` | `supabase-auth:9100` |
| `supabase-edge-functions` | `functions:9000` |
| `supabase-envoy` | `supabase-envoy:9901` |
| `supabase-imgproxy` | `supabase-imgproxy:8081` |
| `supabase-postgres` | `postgres-exporter:9187` |
| `supabase-realtime` | `realtime-dev.supabase-realtime:4000` |
| `supabase-rest` | `supabase-rest:3001` |
| `supabase-supavisor` | `supabase-pooler:4000` |

Storage isn't in that list. `up` only exists for targets the collector
scrapes, and Storage pushes instead. Check it separately:

```bash
curl -sG http://localhost:8428/api/v1/query \
  --data-urlencode 'query=count(count by (__name__) ({job="storage_api"}))' \
  | jq -r '.data.result[0].value[1]'
```

A number is how many distinct Storage metrics have arrived. `null` means
none have.

`supabase-postgres` at `1` confirms `postgres-exporter` is reachable, not
that every group of metrics it produces arrives. Check the group that has
broken before, the `pg_settings` metrics:

```bash
curl -sG http://localhost:8428/api/v1/query \
  --data-urlencode 'query=count({__name__=~"pg_settings_.+"})' \
  | jq -r '.data.result[0].value[1]'
```

`325` on `supabase/postgres:17.6.1.136`. If it's `null` while
`supabase-postgres` is `1`, check the exporter version first - before
`v0.20.0` it drops `pg_settings` entirely on Supabase's Postgres. See
[pipeline internals](pipeline-internals.md#postgres-exporter).

## What gets scraped

```
otel-collector
├── supabase-auth        supabase-auth:9100                    /
├── supabase-rest        supabase-rest:3001                    /metrics
├── supabase-imgproxy    supabase-imgproxy:8081                /metrics
├── supabase-envoy       supabase-envoy:9901                   /stats/prometheus
├── supabase-supavisor   supabase-pooler:4000                  /metrics            Bearer jwt
├── supabase-realtime    realtime-dev.supabase-realtime:4000   /metrics            Bearer jwt
├── supabase-postgres    postgres-exporter:9187                /metrics
├── supabase-edge-functions functions:9000                  /_internal/metrics
│
└── ◄── storage_api      pushed by supabase-storage to otel-collector:4317 (OTLP gRPC)
```

What the overrides change, and why each one is needed:

| Service | `job` | Changed | Why |
| --- | --- | --- | --- |
| Auth (GoTrue) | `supabase-auth` | `GOTRUE_METRICS_ENABLED=true`, `GOTRUE_METRICS_EXPORTER=prometheus` | Off by default, and the default exporter is `opentelemetry`, not `prometheus`. Serves on `:9100` at `/`, not `/metrics` |
| PostgREST (`rest`) | `supabase-rest` | `PGRST_ADMIN_SERVER_HOST=0.0.0.0` | Supabase's compose sets `PGRST_ADMIN_SERVER_HOST: localhost`, which only the container itself can reach. The override also sets `PGRST_ADMIN_SERVER_PORT=3001`. Supabase's compose uses the same value; it's set here so the scrape target doesn't depend on it |
| imgproxy | `supabase-imgproxy` | `IMGPROXY_PROMETHEUS_BIND=:8081` | Off unless set |
| Envoy | `supabase-envoy` | Admin rebound to `0.0.0.0:9901`, restricted to `/stats` with `allow_paths` | Admin listens on `127.0.0.1` by default, and the same port serves `/config_dump` - see [Security considerations](#security-considerations) |
| Storage | `storage_api` | `OTEL_METRICS_ENABLED=true`, `OTEL_EXPORTER_OTLP_ENDPOINT=http://supabase-observability-otel-collector:4317` | Storage pushes over OTLP rather than being scraped |
| Supavisor | `supabase-supavisor` | `METRICS_JWT_SECRET`, from Supabase's `.env` (else `JWT_SECRET`) | On by default. Needs the Bearer JWT from `jwt`, signed with this secret instead of the one your API keys use |
| Realtime | `supabase-realtime` | `METRICS_JWT_SECRET`, same as Supavisor | On by default. Needs the same Bearer JWT |
| Postgres | `supabase-postgres` | Nothing | No endpoint of its own. This project's `postgres-exporter` connects straight to `supabase-db` and serves one |

Env vars and command-line flags are only read when a container is created,
which is why the overrides need `sh run.sh recreate` rather than a
restart.

Kong is opt-in. See [Known limitations](known-limitations.md#gaps-in-what-is-collected)
for the services without scrape jobs.

## Troubleshooting: a metrics job shows 0 or is missing

```
up is 0, or a job is missing
│
├── every job missing ─────────────────► the collector or the metrics store isn't running
│                                        docker ps --filter name=supabase-observability
│                                        then docker logs <the missing container>
│
├── auth / rest / imgproxy / envoy ────► the container was created without the overrides
│                                        check with the commands below
│                                        fix: sh run.sh recreate  (in $SUPABASE_DIR)
│
├── supavisor / realtime ──────────────► jwt is missing, or was signed with a different secret
│                                        than the containers have (the secret changed after jwt
│                                        was written, or they weren't recreated since)
│                                        fix: make up-metrics, force-recreate otel-collector,
│                                        sh run.sh recreate  (in $SUPABASE_DIR)
│
├── postgres ──────────────────────────► .metrics-secrets.env missing or stale, or the
│                                        postgres_exporter role is gone
│                                        fix: make up-metrics
│
├── edge-functions ────────────────────► confirm the Functions main worker serves
│                                        /_internal/metrics on the shared network
│
└── jobs absent, collector up ─────────► it refused data above its memory limit
                                         docker logs supabase-observability-otel-collector
                                         see known-limitations.md
```

Regenerating is covered in [How the secrets are generated](#how-the-secrets-are-generated).

Check whether a Supabase container has the overrides. Use `docker inspect`
rather than `docker exec` - `supabase-auth` and `supabase-rest` have no
shell:

```bash
docker inspect supabase-auth     --format '{{range .Config.Env}}{{println .}}{{end}}' | grep GOTRUE_METRICS
docker inspect supabase-rest     --format '{{range .Config.Env}}{{println .}}{{end}}' | grep PGRST_ADMIN_SERVER_HOST
docker inspect supabase-imgproxy --format '{{range .Config.Env}}{{println .}}{{end}}' | grep IMGPROXY_PROMETHEUS_BIND
docker inspect supabase-storage  --format '{{range .Config.Env}}{{println .}}{{end}}' | grep OTEL_
docker inspect supabase-envoy    --format '{{json .Config.Cmd}}'
```

| Container | Has the overrides when |
| --- | --- |
| `supabase-auth` | `GOTRUE_METRICS_ENABLED=true` and `GOTRUE_METRICS_EXPORTER=prometheus` |
| `supabase-rest` | `PGRST_ADMIN_SERVER_HOST=0.0.0.0` |
| `supabase-imgproxy` | `IMGPROXY_PROMETHEUS_BIND=:8081` |
| `supabase-storage` | `OTEL_METRICS_ENABLED=true` and the `OTEL_EXPORTER_OTLP_ENDPOINT` above |
| `supabase-envoy` | `--config-yaml` followed by the admin block |

If a value is missing, the container predates the registration, or
`COMPOSE_FILE` doesn't list the file. Run `sh run.sh config` in
`$SUPABASE_DIR` before recreating.

**Changed a file in this repo and nothing happened?** The collector reads
`config/metrics/otel-collector.yaml` and the backend's
`otel-collector-exporter.yaml` at startup, and `up -d` doesn't recreate a
container whose only change is a mounted file's contents:

```bash
docker compose -f docker-compose.o11y-metrics.yml up -d --force-recreate otel-collector
```

A change to `overrides/metrics.yml` or `overrides/metrics-envoy.yml`
applies to Supabase's containers instead, so it needs
`sh run.sh recreate` in `$SUPABASE_DIR`.

## Changing log levels with metrics on

`scripts/set-log-levels.sh` recreates the containers it changes, so it has
to carry the metrics overrides along. It does, because it reads
`COMPOSE_FILE`:

```
scripts/set-log-levels.sh apply | reset
│
├── expands COMPOSE_FILE from $SUPABASE_DIR/.env
│     └── includes overrides/metrics.yml
│           rest, auth, storage keep their metrics settings after recreate
│
└── Envoy
      ├── metrics-envoy.yml registered ──► log-levels-envoy.yml is left out.
      │                                    metrics-envoy.yml sets --log-level itself,
      │                                    from SUPABASE_ENVOY_LOG_LEVEL (default info)
      │
      └── not registered ─────────────────► log-levels-envoy.yml, as without metrics
```

The Envoy branch exists because Compose replaces a service's `command`
across files rather than merging it. Both files set Envoy's `command`, so
whichever came last would silently drop the other - see
[pipeline internals](pipeline-internals.md#envoy).

`SUPABASE_ENVOY_LOG_LEVEL` in `.env` works the same either way - see
[../logs/levels.md](../logs/levels.md).

## Switching backends

VictoriaMetrics is currently the only backend. Each backend is a folder
under `config/metrics/backends/`, and `BACKEND_METRICS` names the folder:

```
config/metrics/backends/victoriametrics/
├── compose.yml                    the store container, run as metrics-store
├── otel-collector-exporter.yaml   where the collector sends metrics
└── grafana-datasource.yaml        how Grafana reads the store
```

To add one, copy the folder and rename it. In the new `compose.yml`, keep
the service name `metrics-store` and set the network alias to the folder
name - the exporter's endpoint uses it as the host. Give it the same alias on
the `supabase-observability` network too, which is how Grafana reaches it,
and point the url in `grafana-datasource.yaml` at that alias. Declare the
store's data volume in `docker-compose.o11y-metrics.yml` too: Compose doesn't
carry volume declarations over from the backend's file. Then set `BACKEND_METRICS`
and run `make up-metrics`, which replaces the running store.

## Stopping and removing

```bash
make down-metrics
```

| Goal | Command |
| --- | --- |
| Stop, keep stored metrics | `make down-metrics` |
| Stop and delete stored metrics | `docker compose -f docker-compose.o11y-metrics.yml down -v` |
| Put Supabase's containers back to upstream defaults | Remove the two entries from `COMPOSE_FILE` in `$SUPABASE_DIR/.env`, then `sh run.sh recreate`. The `METRICS_JWT_SECRET` line can stay or go: nothing reads it once the entries are gone |

```
make down-metrics          ──► this project's 3 containers stop
                               Supabase still has its endpoints enabled
                               Storage keeps running normally

remove from COMPOSE_FILE   ──► Supabase back to upstream defaults
 + sh run.sh recreate          required before moving or deleting this repo
```

## Grafana

`make up-dashboards` starts Grafana at `http://127.0.0.1:3000`. Sign in as
`admin` with `GRAFANA_ADMIN_PASSWORD` from `.env`; setup is in
[../README.md](../README.md#start-grafana). The metrics store is already there
as a datasource named `VictoriaMetrics` (type Prometheus, uid `prometheus`),
with a 60s interval to match the collector's default scrape interval. Query it
from Explore. The Overview dashboard reads from this datasource; see
[../dashboards/README.md](../dashboards/README.md).

## Querying (VictoriaMetrics)

VictoriaMetrics ships a UI at `http://localhost:8428/vmui/`.

Queries use [MetricsQL](https://docs.victoriametrics.com/metricsql/), a
superset of PromQL:

| Query | Finds |
| --- | --- |
| `up` | Every scrape target, `1` up or `0` down |
| `up{job="supabase-rest"}` | One target |
| `count by (job) ({job=~".+"})` | Series count per job |
| `count by (__name__) ({job="supabase-auth"})` | Every metric name one job produces |
| `{job="storage_api"}` | Everything Storage has pushed |

Over HTTP, pass the query with `--data-urlencode`:

```bash
curl -sG http://localhost:8428/api/v1/query \
  --data-urlencode 'query=up{job="supabase-auth"}'
```

If you put a query straight into the URL instead, two things break
without an error. `curl` reads unescaped `{` and `}` as its own range
syntax and strips label selectors, unless you pass `-g`. And `+` in a
query string decodes as a space, breaking regexes like `.+`, unless you
write it as `%2B`. `--data-urlencode` avoids both.

### Labels

| Label | From a scrape job | From Storage's push |
| --- | --- | --- |
| `job` | The job's `job_name`, e.g. `supabase-auth` | `storage_api`, from OTel's `service.name` |
| `instance` | The target, e.g. `supabase-auth:9100` | `<container-id>:pid:1`, changes on every recreate |
| `service` | Set on each job in the config, e.g. `supabase-auth` | `supabase-storage`, added by the collector |

`service` is a static label on each scrape job in
`config/metrics/otel-collector.yaml`. Its values are the container names
the log pipeline uses, so one name selects a service in both. For Postgres,
Supavisor and Realtime they differ from `job`: `supabase-db`,
`supabase-pooler` and `realtime-dev.supabase-realtime`. Storage's push
doesn't go through a scrape job, so the collector's
`transform/storage_service` processor adds `service="supabase-storage"`;
`job="storage_api"` still finds it.

## Security considerations

**Envoy's admin port is rebound from `127.0.0.1` to `0.0.0.0`.** The same
port that serves `/stats/prometheus` also serves `/config_dump`, which
returns API keys and JWTs in plaintext. `allow_paths` restricts the
rebound listener to `/stats`, enforced by Envoy itself rather than a proxy
in front of it:

```
supabase-envoy:9901
├── /stats/prometheus                      200
├── /config_dump                           403
└── /config_dump?path=/../stats/prometheus 403
```

A proxy that forwards only `/stats/prometheus` to the admin port is the
shape of
[CVE-2025-24030](https://github.com/envoyproxy/gateway/security/advisories/GHSA-j777-63hf-hx76),
where path traversal reached the rest of the admin handlers. See
[Envoy's `allow_paths`](https://www.envoyproxy.io/docs/envoy/v1.39.0/start/quick-start/admin).

**None of the enabled endpoints is published to the host.** They're
reachable from containers on `supabase_default` only. That network's
trust boundary is anything the Docker daemon attaches to it - any Compose
project declaring it `external: true`, or `docker network connect` - which
in turn takes Docker socket access, effectively root on the host.

**Edge Functions run on this network too.** They execute user-supplied code,
and [Supabase's compose](https://github.com/supabase/supabase/blob/self-hosted/v0.8.2/docker/docker-compose.yml)
gives the functions container `SUPABASE_SERVICE_ROLE_KEY`.

**PostgREST's admin port serves more than metrics.** Rebinding it to
`0.0.0.0` also makes `/live`, `/ready`, and `/schema_cache` reachable from
`supabase_default`. `/schema_cache` returns your tables, relationships,
and functions - see PostgREST's
[admin server](https://docs.postgrest.org/en/v14/references/admin_server.html).

**Two secrets sit on disk in this repo.**

| File | Holds | Mode |
| --- | --- | --- |
| `jwt` | A token signed with `METRICS_JWT_SECRET`, valid for five years | `644` |
| `.metrics-secrets.env` | The password of `postgres_exporter`, a role with only `pg_monitor`, in plaintext inside a connection string | `600` |

Both are gitignored. The token in `jwt` only opens the `/metrics` endpoints
of Realtime and Supavisor, as long as `METRICS_JWT_SECRET` is set in
Supabase's `.env`. Without it, both services use `JWT_SECRET`, and the token
is signed with that instead. The `postgres_exporter` role can't read table
data, but [`pg_monitor`](https://www.postgresql.org/docs/current/predefined-roles.html)
lets it see every session's query text in `pg_stat_activity`, which can
include values written into queries.

**Enabling metrics changes your Supabase `.env`.** It's a change you make
by hand, and it persists: every recreate from then on includes the
overrides. Supabase's git ignores `.env`, so `git status` in your Supabase
checkout won't show it. `sh run.sh config` in `$SUPABASE_DIR` will.

## Platform notes

- `supabase-auth`, `supabase-rest`, and this project's
  `supabase-observability-otel-collector` are distroless - no shell, no
  `curl`/`wget`/`ls`, so `docker exec` into them fails. Read their
  settings with `docker inspect`, and reach their endpoints from a
  throwaway container on the same network:
  ```bash
  docker run --rm --network supabase_default curlimages/curl -s http://supabase-rest:3001/metrics
  ```
- Shell examples use GNU coreutils syntax (Linux default).