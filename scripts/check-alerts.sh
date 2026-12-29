#!/usr/bin/env bash
# Checks the alert rules in config/alerts/rules/ and the Alertmanager files in
# config/alerts/receivers/, and runs the rule tests in config/alerts/tests/.
# Every tool runs from its Docker image, so this needs only Docker. The tests
# take a minute or two.
set -euo pipefail

cd "$(dirname "$0")/.."

# The versions docker-compose.o11y-alerts.yml runs, so an upgrade there is
# checked with the new version.
image() {
  awk -v name="$1:" '$1 == "image:" && index($2, name) == 1 { print $2 }' \
    docker-compose.o11y-alerts.yml
}
VMALERT="$(image victoriametrics/vmalert)"
ALERTMANAGER="$(image prom/alertmanager)"

echo "== vmalert loads the rules"
docker run --rm -v "$PWD/config/alerts:/alerts:ro" \
  "$VMALERT" -rule='/alerts/rules/*.yaml' -dryRun -loggerLevel=ERROR

# promtool accepts only PromQL, so this keeps VictoriaMetrics-only functions
# out of the rules, and another metrics backend can run them too.
echo "== The rules are PromQL"
for file in config/alerts/rules/*.yaml; do
  docker run --rm -i --entrypoint promtool prom/prometheus:v3.5.0 check rules < "$file"
done

echo "== Rule tests"
docker run --rm -v "$PWD/config/alerts:/alerts:ro" \
  "${VMALERT/vmalert:/vmalert-tool:}" unittest --files='/alerts/tests/*.yaml'

echo "== Alertmanager files"
for file in config/alerts/receivers/*.yaml; do
  docker run --rm -v "$PWD/config/alerts/receivers:/receivers:ro" \
    --entrypoint amtool "$ALERTMANAGER" check-config "/receivers/$(basename "$file")"
done
