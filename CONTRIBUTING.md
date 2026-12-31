# Contributing

Thanks for your interest! This project is under active development, and most implementation work is currently done by the maintainers. Bug reports and feedback from real-world use are especially welcome.

For new features or larger changes, please open an issue first. If an issue is assigned, someone is already working on it, and overlapping PRs may be closed.

Small fixes are always welcome — no issue needed.

## Ground rules

- Never modify files under your Supabase `docker/` directory. Compose
  overrides and runtime mechanisms only.
- Verify parser behavior against real captured log lines in `vector vrl`
  before claiming it works.

Working on the pipeline itself and need `vector top`/`vrl`/`tap`? See
[docs/logs/debugging.md](docs/logs/debugging.md).

## Before opening a PR

```bash
bash -n scripts/*.sh
docker exec supabase-observability-vector vector validate \
  --no-environment /etc/vector/base.yaml /etc/vector/backend.yaml
docker run --rm -v "$PWD/config/logs:/cfg:ro" timberio/vector:0.56.0-debian \
  test /cfg/vector.yaml /cfg/tests/db-secrets.yaml
touch jwt
docker run --rm \
  -v "$PWD/config/metrics/otel-collector.yaml:/etc/otel/base.yaml:ro" \
  -v "$PWD/config/metrics/backends/victoriametrics/otel-collector-exporter.yaml:/etc/otel/backend.yaml:ro" \
  -v "$PWD/jwt:/etc/otel/jwt:ro" \
  otel/opentelemetry-collector-contrib:0.153.0 \
  validate --config=/etc/otel/base.yaml --config=/etc/otel/backend.yaml
scripts/check-dashboards.sh
scripts/check-alerts.sh
make verify-logs
```

`touch jwt` keeps Docker from creating a directory at that path when the
file does not exist yet. CI runs the same validate command on every
metrics backend.

`scripts/check-alerts.sh` tests the alert rules. If
you change a rule in `config/alerts/rules/`, change its test in
`config/alerts/tests/` as well.

Group commits by feature, not by file.

## License

Contributions are under [Apache 2.0](LICENSE).
