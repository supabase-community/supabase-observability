local c = import 'common.libsonnet';

c.dashboard(
  'Overview',
  'supabase-overview',
  "Health of a self-hosted Supabase stack at a glance, laid out like Supabase Studio's Observability Overview.",
  [],
  [
    c.row('Needs attention', 1, 0),
    c.metricPanel(
      'stat',
      'Targets down',
      2,
      { h: 4, w: 4, x: 0, y: 1 },
      [
        c.metricTarget('count(up == 0) or vector(0)', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Scrape targets whose last scrape failed (up == 0). Storage pushes its metrics and has no scrape target, so it is not counted here.',
        fieldConfig: {
          defaults: {
            unit: 'none',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 1,
                },
              ],
            },
            decimals: 0,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'API server errors (1h)',
      3,
      { h: 4, w: 4, x: 4, y: 1 },
      [
        c.metricTarget('100 * (sum(increase(envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http",envoy_response_code_class="5"}[1h])) or vector(0)) / sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[1h])) and on() sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[1h])) >= 100', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "5xx responses as a share of all gateway responses in the last hour. Shown only when the gateway answered at least 100 requests. Red from 1%, the rate in Supabase's \"Measure API and Auth server errors\" detection check.",
        fieldConfig: {
          defaults: {
            unit: 'percent',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 1,
                },
              ],
            },
            decimals: 2,
            noValue: 'Under 100 requests',
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Auth server errors (1h)',
      4,
      { h: 4, w: 4, x: 8, y: 1 },
      [
        c.metricTarget('100 * (sum(increase(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="auth",envoy_response_code_class="5"}[1h])) or vector(0)) / sum(increase(envoy_cluster_upstream_rq_total{envoy_cluster_name="auth",envoy_response_code=""}[1h])) and on() sum(increase(envoy_cluster_upstream_rq_total{envoy_cluster_name="auth",envoy_response_code=""}[1h])) >= 100', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "5xx responses from Auth as a share of Auth responses in the last hour. Shown only when Auth answered at least 100 requests. Red from 1%, the rate in Supabase's \"Measure API and Auth server errors\" detection check.",
        fieldConfig: {
          defaults: {
            unit: 'percent',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 1,
                },
              ],
            },
            decimals: 2,
            noValue: 'Under 100 requests',
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Connection pressure',
      5,
      { h: 4, w: 4, x: 12, y: 1 },
      [
        c.metricTarget('100 * sum(pg_stat_activity_count{backend_type="client backend"}) / max(pg_settings_max_connections)', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "Client connections as a share of max_connections. Red from 80%, the threshold in Supabase's \"Check connection pressure\" detection check.",
        fieldConfig: {
          defaults: {
            unit: 'percent',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 80,
                },
              ],
            },
            decimals: 0,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Longest open transaction',
      6,
      { h: 4, w: 4, x: 16, y: 1 },
      [
        c.metricTarget('max(pg_stat_activity_max_tx_duration{state=~"active|idle in transaction.*"}) or vector(0)', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "Age of the oldest transaction that is active or idle in transaction. Red from 30 seconds, the limit in Supabase's \"Find long-running sessions and blockers\" detection check.",
        fieldConfig: {
          defaults: {
            unit: 's',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 30,
                },
              ],
            },
            decimals: 0,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Inactive replication slots',
      7,
      { h: 4, w: 4, x: 20, y: 1 },
      [
        c.metricTarget('count(max_over_time(pg_replication_slots_slot_is_active[5m]) == 0) or vector(0)', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Replication slots that were inactive for the whole last 5 minutes. An inactive slot keeps WAL on disk until it is used again or dropped.',
        fieldConfig: {
          defaults: {
            unit: 'none',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 1,
                },
              ],
            },
            decimals: 0,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.row('Database', 8, 5),
    c.metricPanel(
      'stat',
      'Peak Connections',
      9,
      { h: 4, w: 4, x: 0, y: 6 },
      [
        c.metricTarget('max_over_time(sum(pg_stat_activity_count{backend_type="client backend"})[$__range:1m])', {
          refId: 'A',
          legendFormat: 'Peak',
          instant: true,
          range: false,
        }),
        c.metricTarget('max(pg_settings_max_connections)', {
          refId: 'B',
          legendFormat: 'Limit',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Highest number of client connections in the selected time range, next to max_connections.',
        fieldConfig: {
          defaults: {
            unit: 'none',
            color: {
              mode: 'fixed',
              fixedColor: 'text',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
              ],
            },
            decimals: 0,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'none',
          graphMode: 'none',
          textMode: 'value_and_name',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Database size',
      10,
      { h: 4, w: 4, x: 4, y: 6 },
      [
        c.metricTarget('pg_database_size_bytes{datname="postgres"}', {
          refId: 'A',
          legendFormat: '',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Size of the postgres database.',
        fieldConfig: {
          defaults: {
            unit: 'bytes',
            color: {
              mode: 'fixed',
              fixedColor: 'text',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
              ],
            },
            decimals: 1,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'none',
          graphMode: 'area',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Rollback ratio',
      11,
      { h: 4, w: 4, x: 8, y: 6 },
      [
        c.metricTarget('100 * sum(increase(pg_stat_database_xact_rollback_total{datname="postgres"}[$__range])) / (sum(increase(pg_stat_database_xact_commit_total{datname="postgres"}[$__range])) + sum(increase(pg_stat_database_xact_rollback_total{datname="postgres"}[$__range])))', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Rolled-back transactions as a share of all transactions in the postgres database in the selected time range.',
        fieldConfig: {
          defaults: {
            unit: 'percent',
            color: {
              mode: 'fixed',
              fixedColor: 'text',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
              ],
            },
            decimals: 2,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'none',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Cache hit ratio',
      12,
      { h: 4, w: 4, x: 12, y: 6 },
      [
        c.metricTarget('100 * sum(increase(pg_stat_database_blks_hit_total{datname="postgres"}[$__range])) / (sum(increase(pg_stat_database_blks_hit_total{datname="postgres"}[$__range])) + sum(increase(pg_stat_database_blks_read_total{datname="postgres"}[$__range])))', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Share of block reads served from shared buffers in the postgres database in the selected time range. There is no fixed good value; compare it with your own baseline.',
        fieldConfig: {
          defaults: {
            unit: 'percent',
            color: {
              mode: 'fixed',
              fixedColor: 'text',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
              ],
            },
            decimals: 2,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'none',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Deadlocks',
      13,
      { h: 4, w: 4, x: 16, y: 6 },
      [
        c.metricTarget('sum(increase(pg_stat_database_deadlocks_total{datname="postgres"}[$__range]))', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Deadlocks in the postgres database in the selected time range.',
        fieldConfig: {
          defaults: {
            unit: 'none',
            color: {
              mode: 'thresholds',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
                {
                  color: 'red',
                  value: 1,
                },
              ],
            },
            decimals: 0,
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'background',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'stat',
      'Slot WAL headroom',
      14,
      { h: 4, w: 4, x: 20, y: 6 },
      [
        c.metricTarget('min(pg_replication_slots_safe_wal_size_bytes)', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Smallest amount of WAL that can still be written before a replication slot is invalidated (safe_wal_size). Empty when there are no replication slots or when max_slot_wal_keep_size is -1 (no limit).',
        fieldConfig: {
          defaults: {
            unit: 'bytes',
            color: {
              mode: 'fixed',
              fixedColor: 'text',
            },
            thresholds: {
              mode: 'absolute',
              steps: [
                {
                  color: 'green',
                  value: null,
                },
              ],
            },
            decimals: 1,
            noValue: 'No limit or no slots',
          },
          overrides: [],
        },
        options: {
          reduceOptions: {
            calcs: [
              'lastNotNull',
            ],
            fields: '',
            values: false,
          },
          colorMode: 'none',
          graphMode: 'none',
          textMode: 'auto',
          justifyMode: 'auto',
          orientation: 'auto',
          wideLayout: true,
          showPercentChange: false,
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'Database Connections',
      15,
      { h: 8, w: 24, x: 0, y: 10 },
      [
        c.metricTarget('sum by (usename) (pg_stat_activity_count{backend_type="client backend",usename=~"postgres|authenticator|supabase_admin|supabase_auth_admin|supabase_storage_admin"})', {
          refId: 'A',
          legendFormat: '{{usename}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(pg_stat_activity_count{backend_type="client backend",usename!~"postgres|authenticator|supabase_admin|supabase_auth_admin|supabase_storage_admin"})', {
          refId: 'B',
          legendFormat: 'Other roles',
          instant: false,
          range: true,
        }),
        c.metricTarget('max(pg_settings_max_connections)', {
          refId: 'C',
          legendFormat: 'Max connections',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Client connections by role, stacked, against max_connections. Roles are named the way Supabase Studio names them.',
        fieldConfig: {
          defaults: {
            unit: 'none',
            decimals: 0,
            min: 0,
            custom: {
              drawStyle: 'line',
              fillOpacity: 30,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: 'postgres',
              },
              properties: [
                {
                  id: 'displayName',
                  value: 'Postgres',
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'authenticator',
              },
              properties: [
                {
                  id: 'displayName',
                  value: 'PostgREST',
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'supabase_admin',
              },
              properties: [
                {
                  id: 'displayName',
                  value: 'Reserved',
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'supabase_auth_admin',
              },
              properties: [
                {
                  id: 'displayName',
                  value: 'Auth',
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'supabase_storage_admin',
              },
              properties: [
                {
                  id: 'displayName',
                  value: 'Storage',
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'Max connections',
              },
              properties: [
                {
                  id: 'custom.stacking',
                  value: {
                    mode: 'none',
                    group: 'A',
                  },
                },
                {
                  id: 'custom.fillOpacity',
                  value: 0,
                },
                {
                  id: 'custom.lineStyle',
                  value: {
                    fill: 'dash',
                    dash: [
                      10,
                      10,
                    ],
                  },
                },
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.row('Service health', 16, 18),
    c.metricPanel(
      'table',
      'Service health',
      17,
      { h: 10, w: 24, x: 0, y: 19 },
      [
        c.metricTarget('sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")', {
          refId: 'A',
          legendFormat: '',
          instant: true,
          range: false,
          format: 'table',
        }),
        c.metricTarget('100 * ((sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code_class="5"}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http",envoy_response_code_class="5"}[$__range])), "envoy_cluster_name", "gateway", "", "")) or (0 * (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")))) / (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")) and (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")) > 0', {
          refId: 'B',
          legendFormat: '',
          instant: true,
          range: false,
          format: 'table',
        }),
        c.metricTarget('histogram_quantile(0.95, sum by (envoy_cluster_name, le) (rate(envoy_cluster_upstream_rq_time_bucket{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__range]))) or label_replace(histogram_quantile(0.95, sum by (le) (rate(envoy_http_downstream_rq_time_bucket{envoy_http_conn_manager_prefix="ingress_http"}[$__range]))), "envoy_cluster_name", "gateway", "", "")', {
          refId: 'C',
          legendFormat: '',
          instant: true,
          range: false,
          format: 'table',
        }),
        c.metricTarget('((sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")) >= bool 100) * (1 + (((100 * ((sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code_class="5"}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http",envoy_response_code_class="5"}[$__range])), "envoy_cluster_name", "gateway", "", "")) or (0 * (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")))) / (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")) and (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")) > 0) >= bool 1) or (0 * (sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) or label_replace(sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range])), "envoy_cluster_name", "gateway", "", "")))))', {
          refId: 'D',
          legendFormat: '',
          instant: true,
          range: false,
          format: 'table',
        }),
        c.metricTarget('label_replace(vector(1), "envoy_cluster_name", "gateway", "", "") or label_replace(vector(2), "envoy_cluster_name", "rest", "", "") or label_replace(vector(3), "envoy_cluster_name", "auth", "", "") or label_replace(vector(4), "envoy_cluster_name", "functions", "", "") or label_replace(vector(5), "envoy_cluster_name", "storage", "", "") or label_replace(vector(6), "envoy_cluster_name", "realtime", "", "")', {
          refId: 'E',
          legendFormat: '',
          instant: true,
          range: false,
          format: 'table',
        }),
      ],
      {
        description: 'Per-service totals for the selected time range, in the order Supabase Studio lists them. Status follows Studio: Unknown under 100 requests, Unhealthy at 1% errors or more, Healthy otherwise. Errors are 5xx responses. Latency is the 95th percentile in milliseconds.',
        links: [
          {
            title: 'API Gateway dashboard',
            url: '/d/supabase-gateway?${__url_time_range}',
            targetBlank: false,
          },
        ],
        transformations: [
          {
            id: 'merge',
            options: {},
          },
          {
            id: 'filterByValue',
            options: {
              type: 'exclude',
              match: 'any',
              filters: [
                {
                  fieldName: 'Value #A',
                  config: {
                    id: 'isNull',
                    options: {},
                  },
                },
              ],
            },
          },
          {
            id: 'sortBy',
            options: {
              sort: [
                {
                  field: 'Value #E',
                  desc: false,
                },
              ],
            },
          },
          {
            id: 'organize',
            options: {
              excludeByName: {
                Time: true,
                'Value #E': true,
              },
              indexByName: {
                envoy_cluster_name: 0,
                'Value #D': 1,
                'Value #A': 2,
                'Value #B': 3,
                'Value #C': 4,
              },
              renameByName: {
                envoy_cluster_name: 'Service',
                'Value #A': 'Requests',
                'Value #B': 'Error rate',
                'Value #C': 'p95 latency',
                'Value #D': 'Status',
              },
            },
          },
        ],
        fieldConfig: {
          defaults: {
            custom: {
              align: 'auto',
              cellOptions: {
                type: 'auto',
              },
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: 'Service',
              },
              properties: [
                {
                  id: 'custom.width',
                  value: 200,
                },
                {
                  id: 'mappings',
                  value: [
                    {
                      type: 'value',
                      options: {
                        gateway: {
                          text: 'API Gateway',
                          index: 0,
                        },
                        rest: {
                          text: 'PostgREST',
                          index: 1,
                        },
                        auth: {
                          text: 'Auth',
                          index: 2,
                        },
                        functions: {
                          text: 'Edge Functions',
                          index: 3,
                        },
                        storage: {
                          text: 'Storage',
                          index: 4,
                        },
                        realtime: {
                          text: 'Realtime',
                          index: 5,
                        },
                      },
                    },
                  ],
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'Status',
              },
              properties: [
                {
                  id: 'mappings',
                  value: [
                    {
                      type: 'value',
                      options: {
                        '0': {
                          text: 'Unknown',
                          color: 'gray',
                          index: 0,
                        },
                        '1': {
                          text: 'Healthy',
                          color: 'green',
                          index: 1,
                        },
                        '2': {
                          text: 'Unhealthy',
                          color: 'red',
                          index: 2,
                        },
                      },
                    },
                  ],
                },
                {
                  id: 'custom.width',
                  value: 140,
                },
                {
                  id: 'custom.cellOptions',
                  value: {
                    type: 'color-background',
                    mode: 'basic',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'Requests',
              },
              properties: [
                {
                  id: 'unit',
                  value: 'short',
                },
                {
                  id: 'decimals',
                  value: 0,
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'Error rate',
              },
              properties: [
                {
                  id: 'unit',
                  value: 'percent',
                },
                {
                  id: 'decimals',
                  value: 2,
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'p95 latency',
              },
              properties: [
                {
                  id: 'unit',
                  value: 'ms',
                },
                {
                  id: 'decimals',
                  value: 1,
                },
              ],
            },
          ],
        },
        options: {
          showHeader: true,
          cellHeight: 'sm',
          footer: {
            show: false,
          },
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'API Gateway',
      18,
      { h: 7, w: 8, x: 0, y: 29 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Responses per second from the gateway by status class, including requests the gateway rejected itself (for example a missing API key).',
        interval: '2m',
        links: [
          {
            title: 'API Gateway dashboard',
            url: '/d/supabase-gateway?${__url_time_range}',
            targetBlank: false,
          },
        ],
        fieldConfig: {
          defaults: {
            unit: 'reqps',
            min: 0,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: '2xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '3xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'blue',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '4xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'yellow',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '5xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'PostgREST',
      19,
      { h: 7, w: 8, x: 8, y: 29 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="rest"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Responses per second from PostgREST through the gateway by status class.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'reqps',
            min: 0,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: '2xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '3xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'blue',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '4xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'yellow',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '5xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'Auth',
      20,
      { h: 7, w: 8, x: 16, y: 29 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="auth"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Responses per second from Auth through the gateway by status class.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'reqps',
            min: 0,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: '2xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '3xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'blue',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '4xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'yellow',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '5xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'Edge Functions',
      21,
      { h: 7, w: 8, x: 0, y: 36 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="functions"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Responses per second from Edge Functions through the gateway by status class.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'reqps',
            min: 0,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: '2xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '3xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'blue',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '4xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'yellow',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '5xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'Storage',
      22,
      { h: 7, w: 8, x: 8, y: 36 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="storage"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Responses per second from Storage through the gateway by status class.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'reqps',
            min: 0,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: '2xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '3xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'blue',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '4xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'yellow',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '5xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.metricPanel(
      'timeSeries',
      'Realtime',
      23,
      { h: 7, w: 8, x: 16, y: 36 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="realtime"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Responses per second from Realtime through the gateway by status class.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'reqps',
            min: 0,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: '2xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '3xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'blue',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '4xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'yellow',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: '5xx',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'list',
            placement: 'bottom',
            showLegend: true,
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
  ],
)
