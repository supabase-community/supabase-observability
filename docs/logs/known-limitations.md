# Known limitations

What is currently wrong or incomplete in the log pipeline, where each issue
comes from, and whether there is a workaround.

Some of these come from upstream Supabase's own Vector config, which this
pipeline reuses the shape of, and some are this project's own. The
distinction matters mainly for where a fix would land, so each row says
which.

## Issues you can see in query results

| Issue | Where it's from | Workaround |
| --- | --- | --- |
| REST and unstructured Edge Function lines default to `severity:"info"` | These lines carry no parsed severity marker; structured Edge Function records do carry level or HTTP status | Filter by `appname` and read the message |
| `db_logs`'s severity regex is greedy - a `LOG:` line whose query text contains a word like `ERROR` can be misread as `error` | Upstream's `vector.yml`, same regex | Check the actual level in `_msg` |
| `db_secrets` masks a secret only in a statement it can recognize. A failed statement with a misspelled `PASSWORD` keyword, and a password passed to a function of your own (logged when `log_statement` is `mod` or `all`, or when the call fails), keep the value in clear text. A setting written with `set_config(...)` or a plain `SET`, such as `SET app.jwt_secret = ...` (logged when `log_statement` is `all`, or when the statement fails), is not masked either. Header names the filter does not know (for example `x-api-key` with a value that is not a JWT or `Bearer` token) are not masked | Statement text carries no marker for a secret, so no filter can find every form | Set passwords with psql's `\password`, or follow [Supabase's guide](https://supabase.com/kb/troubleshooting/provisioning-credentials-without-log-exposure) |
| Docker's own log file and `docker logs supabase-db` keep the original text, and logs stored before `db_secrets` was added are not changed | Docker stores what Postgres writes before Vector reads it, and the masking applies only to events that pass through the pipeline from now on | Limit who can read the host's Docker logs. If old entries in the log store hold secrets, delete them from the store |
| `db_secrets` can also mask a statement that sets no secret: a `CREATE` or `ALTER` statement that contains `role`, `user`, `group`, `server` or `subscription` is masked from the word `password` (or from `options`, when `server` appears) to the end of the entry, for example `CREATE TABLE "user" (id int, password text, note text)` | The match is loose on purpose. A failed statement such as `CREATE OR REPLACE SERVER ... OPTIONS (api_key ...)` has other words between `CREATE` and `SERVER`, and a stricter match would let its key through | Read the statement from the migration or script that ran it |
| Gateway lines matching neither the access nor the error format are dropped by both transforms and never reach the store | Upstream's `vector.yml` uses the same abort-on-failure shape | Read them directly with `docker logs <gateway>`. See [pipeline internals](pipeline-internals.md#kong-and-envoy-each-split-into-two-transforms) for measured counts |
| Realtime's startup shell trace does not match its log format, so those lines reach the store with no `metadata.level` | Realtime's entrypoint script, not a parser problem | Query `_msg` rather than `metadata.level` for startup lines |
| A successful non-probe request to Realtime or Supavisor stores its request line but not its response line, so the status code is missing | This pipeline's health check filter, which judges responses by status | Failing requests keep both lines. For success rates, use metrics rather than logs |
| A quoted LogSQL phrase ending in `_` (e.g. `"prefix_"`) matches nothing, even when a value like `prefix_1` is stored - VictoriaLogs tokenizes on `_` | VictoriaLogs' own tokenizer, not this pipeline | Search the exact value, or drop the quotes. See [README.md](README.md#querying-victorialogs) |

## Issues in how the pipeline behaves

| Issue | Where it's from | Status |
| --- | --- | --- |
| `.stream` (stdout vs stderr) is deleted in `project_logs`, so that distinction never reaches the store | Matches upstream's own log shape | Not planned - would diverge from upstream's field set |
| Timestamp basis differs per service - some parse `_time` from the log body, others keep Docker's collection time, see [fields.md](fields.md#_time-and-metadatatimestamp) | Mostly upstream's `vector.yml`, same split | Design decision needed if this needs unifying |
| Vector downtime (deploy, crash, restart) is a permanent gap in every routed service's logs - `docker_logs` does not replay history on restart | Vector's own source behavior, not Supabase-specific | No workaround at the pipeline level. The lines still exist in each container's own log file (`docker logs <service>`) if you need them. See [pipeline internals](pipeline-internals.md#docker_logs-startup-behavior) |
| `envoy_engine_logs`'s malformed-timestamp handling has never been observed running against a real malformed timestamp | This pipeline's own code (upstream has no transform for Envoy's engine-log format) | Compiles and passes `vector validate`; not known to be broken, just not confirmed live |
| A backend outage beyond what the sink's buffer can hold still loses whatever was generated during it. `retry_max_duration_secs` (30s) governs how long a single batch retries before being discarded - this value is Vector's own default, unchanged, and now stated explicitly on both sinks rather than left implicit on one | Vector's own defaults, not Supabase-specific | VictoriaLogs' sink uses a disk buffer; confirmed live to survive a full 5-minute outage without loss. Loki's sink could not get the same treatment - see next row |
| With a disk buffer on the `loki` sink, Vector 0.56.0 hangs on shutdown instead of exiting | Vector's disk buffer with the `loki` sink type. The `elasticsearch` sink type used for VictoriaLogs shuts down normally with the same buffer | The Loki sink (`config/logs/backends/loki/vector-sink.yaml`) stays on the memory buffer, so unlike VictoriaLogs its queued events don't survive a Vector restart |
| `verify-logs.sh` confirms each service is reaching the store, not that each service's parsers produced fields | This pipeline's own scope choice | A service emitting only unparsed lines still passes - check fields with the queries in [fields.md](fields.md). Some services also produce traffic without a gateway request (Realtime's own health probe, direct `psql` calls to `db`), so their `✓` does not confirm the gateway path specifically |

## Differences from upstream's vector.yml

These are differences in upstream Supabase's own `vector.yml` that this
pipeline does not carry. They are listed here because the behavior is
different from what you would see on a stock self-hosted stack, and because
anyone comparing the two configs will want to know the divergence is
deliberate.

| Upstream behavior | Here |
| --- | --- |
| `kong_err` reuses one `err` variable for the line parse and the request split, so an error line with no request block takes the failure path and is dropped | Separate variable for the split; startup warnings and other request-less error lines are kept |
| `kong_err` sets `status_code: 200` and `method: GET` before parsing, on a format that carries neither | Neither is set. Kong error lines have no `metadata.response.status_code` |
| `auth_logs` merges the parsed payload without deduping, leaving `metadata.time` alongside `metadata.timestamp` and the raw JSON in the message field | Deduped after merge, matching what `storage_logs` already did |
| `storage_logs` extracts 5 fields and drops the rest, including the whole `error` object | Full payload merged |
| `rest_logs` uses a greedy `.*` for the timestamp group, so a message containing a second `": "` fails the parse and the event is lost | Non-greedy `.*?` |
| `db_logs`'s severity list omits `DEBUG`, so debug lines land as `LOG` | `DEBUG` added |
| Each line Postgres writes is its own event, so an error's `STATEMENT`, `DETAIL`, `HINT` and `CONTEXT` lines and the continued lines of a multi-line statement land apart from their entry, as `LOG` | A separate `docker_db` source joins them, so each Postgres entry is one event |
| Secrets in Postgres statements (role passwords, server options, webhook and `pg_cron` keys, Vault writes) reach the store as written | `db_secrets` masks them, as [README.md](README.md#security-considerations) describes |
| Realtime's metadata regex expects `time [level] msg` immediately, with no handling for the `key=value` pairs real lines carry in between, so those lines don't match and get no `metadata.level` | `(?:\S+=\S+ )*` plus `parse_key_value` |
| Envoy's engine-log format has no transform upstream - access logs already route through the shared Kong transforms, but engine lines hit `kong_err`'s abort-on-parse-failure and are dropped | Separate `envoy_engine_logs` transform added |
| No Supavisor route | Route added |
| Edge Function request and internal records go to one Logflare source and runtime records to another, and the stream marker is deleted before sending | One transform keeps all three streams in the same store and keeps the marker as `function_log_stream` |
| A runtime or internal `level` is copied as sent | A level that is missing or not a string becomes `info`, so the severity step cannot fail on it |

## Not covered yet

Metrics, traces, per-service dashboards, and
Kubernetes are all tracked on the [repo README](../../README.md#status), not
duplicated here.

## Edge Function producer limits

The upstream event worker limits console output to 100 messages per function
per second and emits a summary with `metadata.dropped_count`. Lifecycle events
bypass that quota. Console messages are sanitized and truncated upstream;
Vector cannot recover the discarded content.

Execution IDs identify workers, not individual requests; see the
[field reference](fields.md#edge-functions-supabase-edge-functions) for
correlation and duration semantics.

If the event worker stops after startup, functions that write to the console
can fail even while the `functions` container passes its TCP healthcheck.
If this happens, run `docker compose restart functions` to bring the event
worker back up.

## Reporting

If you hit something not listed here, open an issue on this repository
rather than the Supabase repositories. Include which gateway you run (Envoy
or Kong), your `BACKEND_LOGS` value, and the output of `make verify-logs`.
