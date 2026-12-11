local c = import 'common.libsonnet';

c.dashboard(
  'Data API',
  'supabase-rest',
  "Requests, errors, response speed and traffic for PostgREST behind the Envoy gateway, laid out like Supabase Studio's Data API report, with PostgREST's own pool and cache metrics below.",
  [
    {
      type: 'link',
      title: 'Overview',
      url: '/d/supabase-overview',
      icon: 'dashboard',
      keepTime: true,
      includeVars: false,
      targetBlank: false,
      asDropdown: false,
      tags: [],
    },
  ],
  [
    c.row('Data API', 1, 0),
    c.metricPanel(
      'timeSeries',
      'Total Requests',
      2,
      { h: 8, w: 12, x: 0, y: 1 },
      [
        c.metricTarget('sum(rate(envoy_cluster_upstream_rq_total{envoy_cluster_name="rest",envoy_response_code=""}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Requests',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_rq_total{envoy_cluster_name="rest",envoy_response_code=""}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Requests',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Requests that reached PostgREST through the gateway. Requests the gateway rejected itself are not counted here. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'none',
                group: 'A',
              },
              showPoints: 'never',
              axisLabel: 'Per second',
            },
            min: 0,
          },
          overrides: [
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'A',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: true,
                    tooltip: false,
                    viz: false,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'TA',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: false,
                    tooltip: true,
                    viz: true,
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
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'green',
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
            ],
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
      'Response Errors',
      3,
      { h: 8, w: 12, x: 12, y: 1 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="rest",envoy_response_code_class=~"4|5"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_response_code_class) (increase(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="rest",envoy_response_code_class=~"4|5"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Responses from PostgREST with a 4xx or 5xx status code. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            noValue: 'No errors',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
              axisLabel: 'Per second',
            },
            min: 0,
          },
          overrides: [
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
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'A',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: true,
                    tooltip: false,
                    viz: false,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'TA',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: false,
                    tooltip: true,
                    viz: true,
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
            ],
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
      'Response Speed',
      4,
      { h: 8, w: 12, x: 0, y: 9 },
      [
        c.metricTarget('sum(rate(envoy_cluster_upstream_rq_time_sum{envoy_cluster_name="rest"}[$__rate_interval])) / sum(rate(envoy_cluster_upstream_rq_time_count{envoy_cluster_name="rest"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Average',
          instant: false,
          range: true,
        }),
        c.metricTarget('histogram_quantile(0.95, sum by (le) (rate(envoy_cluster_upstream_rq_time_bucket{envoy_cluster_name="rest"}[$__rate_interval])))', {
          refId: 'B',
          legendFormat: 'p95',
          instant: false,
          range: true,
        }),
      ],
      {
        description: "Time from the gateway sending a request to PostgREST until PostgREST's response is complete, in milliseconds. Average is the measure Studio shows, and p95 is the 95th percentile. Requests the gateway rejected itself are left out because they never reach PostgREST.",
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'ms',
            decimals: 1,
            noValue: 'No requests',
            custom: {
              drawStyle: 'line',
              fillOpacity: 10,
              lineWidth: 1,
              stacking: {
                mode: 'none',
                group: 'A',
              },
              showPoints: 'never',
              spanNulls: false,
            },
            min: 0,
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: 'p95',
              },
              properties: [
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
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
              'max',
            ],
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
      'Network Traffic',
      5,
      { h: 8, w: 12, x: 12, y: 9 },
      [
        c.metricTarget('sum(rate(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name="rest"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Ingress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(rate(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name="rest"}[$__rate_interval]))', {
          refId: 'B',
          legendFormat: 'Egress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name="rest"}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Ingress',
          instant: true,
          range: false,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name="rest"}[$__range]))', {
          refId: 'TB',
          legendFormat: 'Egress',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Bytes between the gateway and PostgREST. Ingress, above the axis, is what the gateway sent to PostgREST, which is the requests. Egress, below the axis, is what PostgREST sent back, which is the responses. Both count headers as well as bodies. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'decbytes',
            decimals: 1,
            noValue: 'No requests',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'none',
                group: 'A',
              },
              showPoints: 'never',
              axisLabel: 'Per second',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byRegexp',
                options: '(^| )[Ee]gress$',
              },
              properties: [
                {
                  id: 'custom.transform',
                  value: 'negative-Y',
                },
                {
                  id: 'custom.stacking',
                  value: {
                    mode: 'normal',
                    group: 'B',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'A',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: true,
                    tooltip: false,
                    viz: false,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'B',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: true,
                    tooltip: false,
                    viz: false,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'TA',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: false,
                    tooltip: true,
                    viz: true,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'TB',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: false,
                    tooltip: true,
                    viz: true,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byName',
                options: 'Ingress',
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
                options: 'Egress',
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
          ],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
            ],
          },
          tooltip: {
            mode: 'multi',
            sort: 'desc',
          },
        },
      },
    ),
    c.row('PostgREST', 6, 17),
    c.metricPanel(
      'timeSeries',
      'Pool Connections',
      7,
      { h: 8, w: 6, x: 0, y: 18 },
      [
        c.metricTarget('pgrst_db_pool_available{job="supabase-rest"}', {
          refId: 'A',
          legendFormat: 'Idle',
          instant: false,
          range: true,
        }),
        c.metricTarget('pgrst_db_pool_max{job="supabase-rest"}', {
          refId: 'B',
          legendFormat: 'Limit',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Database connections PostgREST holds open. Idle is how many are open and free right now. Limit is the pool size. PostgREST opens connections only when it needs them, so Idle is often low. The signal to watch is Pool Waiting and Timeouts. Studio has no chart for this.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            decimals: 0,
            noValue: 'No data',
            custom: {
              drawStyle: 'line',
              fillOpacity: 10,
              lineWidth: 1,
              stacking: {
                mode: 'none',
                group: 'A',
              },
              showPoints: 'never',
              spanNulls: false,
            },
            min: 0,
          },
          overrides: [],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
              'max',
            ],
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
      'Pool Waiting and Timeouts',
      8,
      { h: 8, w: 6, x: 6, y: 18 },
      [
        c.metricTarget('pgrst_db_pool_waiting{job="supabase-rest"}', {
          refId: 'A',
          legendFormat: 'Waiting',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(rate(pgrst_db_pool_timeouts_total{job="supabase-rest"}[$__rate_interval]))', {
          refId: 'B',
          legendFormat: 'Timeouts',
          instant: false,
          range: true,
        }),
      ],
      {
        description: "Requests waiting for a connection from PostgREST's pool, and requests that gave up waiting. A timeout means PostgREST returned an error to the client. Studio has no chart for this. Timeouts are a rate per second, on the right axis.",
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            noValue: 'No data',
            custom: {
              drawStyle: 'line',
              fillOpacity: 10,
              lineWidth: 1,
              stacking: {
                mode: 'none',
                group: 'A',
              },
              showPoints: 'never',
              spanNulls: false,
              axisLabel: 'Waiting requests',
            },
            min: 0,
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: 'Timeouts',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'red',
                  },
                },
                {
                  id: 'custom.axisPlacement',
                  value: 'right',
                },
                {
                  id: 'custom.axisLabel',
                  value: 'Timeouts per second',
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
              'max',
            ],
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
      'Schema Cache Loads',
      9,
      { h: 8, w: 6, x: 12, y: 18 },
      [
        c.metricTarget('sum by (status) (rate(pgrst_schema_cache_loads_total{job="supabase-rest"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{status}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (status) (increase(pgrst_schema_cache_loads_total{job="supabase-rest"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{status}}',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'How many times PostgREST loaded its schema cache, by result. A load happens at startup and after a schema change. FAIL means PostgREST could not read the database schema. Studio has no chart for this. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            noValue: 'No loads',
            custom: {
              drawStyle: 'bars',
              fillOpacity: 80,
              lineWidth: 1,
              stacking: {
                mode: 'normal',
                group: 'A',
              },
              showPoints: 'never',
              axisLabel: 'Per second',
            },
            min: 0,
          },
          overrides: [
            {
              matcher: {
                id: 'byName',
                options: 'SUCCESS',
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
                options: 'FAIL',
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
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'A',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: true,
                    tooltip: false,
                    viz: false,
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byFrameRefID',
                options: 'TA',
              },
              properties: [
                {
                  id: 'custom.hideFrom',
                  value: {
                    legend: false,
                    tooltip: true,
                    viz: true,
                  },
                },
              ],
            },
          ],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
            ],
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
      'JWT Cache Hit Ratio',
      10,
      { h: 8, w: 6, x: 18, y: 18 },
      [
        c.metricTarget('sum(rate(pgrst_jwt_cache_hits_total{job="supabase-rest"}[$__rate_interval])) / sum(rate(pgrst_jwt_cache_requests_total{job="supabase-rest"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Hit ratio',
          instant: false,
          range: true,
        }),
      ],
      {
        description: 'Share of JWT checks that PostgREST served from its JWT cache. A low ratio means PostgREST checks the token again for most requests. Studio has no chart for this.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'percentunit',
            decimals: 0,
            noValue: 'No lookups',
            custom: {
              drawStyle: 'line',
              fillOpacity: 10,
              lineWidth: 1,
              stacking: {
                mode: 'none',
                group: 'A',
              },
              showPoints: 'never',
              spanNulls: false,
            },
            min: 0,
            max: 1,
          },
          overrides: [],
        },
        options: {
          legend: {
            displayMode: 'table',
            placement: 'bottom',
            showLegend: true,
            calcs: [
              'lastNotNull',
              'min',
            ],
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
