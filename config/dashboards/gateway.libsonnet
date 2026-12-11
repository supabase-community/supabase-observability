local c = import 'common.libsonnet';

c.dashboard(
  'API Gateway',
  'supabase-gateway',
  "Requests, errors, response speed and traffic through the Envoy gateway, laid out like Supabase Studio's API Gateway report.",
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
    c.row('API Gateway', 1, 0),
    c.metricPanel(
      'timeSeries',
      'Total Requests',
      2,
      { h: 8, w: 12, x: 0, y: 1 },
      [
        c.metricTarget('sum(rate(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Requests',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(envoy_http_downstream_rq_total{envoy_http_conn_manager_prefix="ingress_http"}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Requests',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Every request the gateway answered, including requests it rejected itself (for example a missing or wrong API key) and requests to Studio and pg-meta. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http",envoy_response_code_class=~"4|5"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_response_code_class) (increase(envoy_http_downstream_rq_xx_total{envoy_http_conn_manager_prefix="ingress_http",envoy_response_code_class=~"4|5"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Responses with a 4xx or 5xx status code, including the 401 and 403 responses the gateway returns itself when an API key is missing or wrong. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
        c.metricTarget('sum(rate(envoy_cluster_upstream_rq_time_sum{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval])) / sum(rate(envoy_cluster_upstream_rq_time_count{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Average',
          instant: false,
          range: true,
        }),
        c.metricTarget('histogram_quantile(0.95, sum by (le) (rate(envoy_cluster_upstream_rq_time_bucket{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval])))', {
          refId: 'B',
          legendFormat: 'p95',
          instant: false,
          range: true,
        }),
      ],
      {
        description: "Time from the gateway sending a request to a service until the service's response is complete, in milliseconds. Average is the measure Studio shows, and p95 is the 95th percentile. Realtime's response time covers only its HTTP API requests, because Envoy records no response time for WebSocket connections. Requests the gateway rejected itself are left out because they never reach a service.",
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
        c.metricTarget('sum(rate(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Ingress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(rate(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval]))', {
          refId: 'B',
          legendFormat: 'Egress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Ingress',
          instant: true,
          range: false,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__range]))', {
          refId: 'TB',
          legendFormat: 'Egress',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Bytes between the gateway and PostgREST, Auth, Edge Functions, Storage and Realtime. Ingress is what the gateway sent to the services, which is the requests. Egress is what the services sent back, which is the responses. Both count headers as well as bodies. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
    c.row('By service', 6, 17),
    c.metricPanel(
      'timeSeries',
      'Total Requests by service',
      7,
      { h: 8, w: 12, x: 0, y: 18 },
      [
        c.metricTarget('sum by (envoy_cluster_name) (rate(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_cluster_name}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code=""}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_cluster_name}}',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Requests that reached each service through the gateway. Requests the gateway rejected itself are not counted here. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        transformations: [
          {
            id: 'renameByRegex',
            options: {
              regex: '^rest(.*)$',
              renamePattern: 'PostgREST$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^auth(.*)$',
              renamePattern: 'Auth$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^functions(.*)$',
              renamePattern: 'Edge Functions$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^storage(.*)$',
              renamePattern: 'Storage$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^realtime(.*)$',
              renamePattern: 'Realtime$1',
            },
          },
        ],
        fieldConfig: {
          defaults: {
            unit: 'short',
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
              axisLabel: 'Per second',
            },
            min: 0,
          },
          overrides: [
            {
              matcher: {
                id: 'byRegexp',
                options: '^PostgREST( .*)?$',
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
                id: 'byRegexp',
                options: '^Auth( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'purple',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Edge Functions( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'orange',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Storage( .*)?$',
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
                id: 'byRegexp',
                options: '^Realtime( .*)?$',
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
      'Response Errors by service',
      8,
      { h: 8, w: 12, x: 12, y: 18 },
      [
        c.metricTarget('sum by (envoy_cluster_name) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code_class=~"4|5"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_cluster_name}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime",envoy_response_code_class=~"4|5"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_cluster_name}}',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Responses with a 4xx or 5xx status code from each service. The 401 and 403 responses the gateway returns itself are only in Response Errors above. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        transformations: [
          {
            id: 'renameByRegex',
            options: {
              regex: '^rest(.*)$',
              renamePattern: 'PostgREST$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^auth(.*)$',
              renamePattern: 'Auth$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^functions(.*)$',
              renamePattern: 'Edge Functions$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^storage(.*)$',
              renamePattern: 'Storage$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^realtime(.*)$',
              renamePattern: 'Realtime$1',
            },
          },
        ],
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
                id: 'byRegexp',
                options: '^PostgREST( .*)?$',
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
                id: 'byRegexp',
                options: '^Auth( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'purple',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Edge Functions( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'orange',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Storage( .*)?$',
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
                id: 'byRegexp',
                options: '^Realtime( .*)?$',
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
      'Response Speed by service',
      9,
      { h: 8, w: 12, x: 0, y: 26 },
      [
        c.metricTarget('sum by (envoy_cluster_name) (rate(envoy_cluster_upstream_rq_time_sum{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval])) / sum by (envoy_cluster_name) (rate(envoy_cluster_upstream_rq_time_count{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: '{{envoy_cluster_name}}',
          instant: false,
          range: true,
        }),
      ],
      {
        description: "Average time from the gateway sending a request to each service until the response is complete, in milliseconds. Realtime's response time covers only its HTTP API requests, because Envoy records no response time for WebSocket connections.",
        interval: '2m',
        transformations: [
          {
            id: 'renameByRegex',
            options: {
              regex: '^rest(.*)$',
              renamePattern: 'PostgREST$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^auth(.*)$',
              renamePattern: 'Auth$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^functions(.*)$',
              renamePattern: 'Edge Functions$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^storage(.*)$',
              renamePattern: 'Storage$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^realtime(.*)$',
              renamePattern: 'Realtime$1',
            },
          },
        ],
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
                id: 'byRegexp',
                options: '^PostgREST( .*)?$',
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
                id: 'byRegexp',
                options: '^Auth( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'purple',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Edge Functions( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'orange',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Storage( .*)?$',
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
                id: 'byRegexp',
                options: '^Realtime( .*)?$',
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
      'Network Traffic by service',
      10,
      { h: 8, w: 12, x: 12, y: 26 },
      [
        c.metricTarget('sum by (envoy_cluster_name) (rate(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_cluster_name}} ingress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_cluster_name) (rate(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__rate_interval])) > 0', {
          refId: 'B',
          legendFormat: '{{envoy_cluster_name}} egress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_cluster_name}} ingress',
          instant: true,
          range: false,
        }),
        c.metricTarget('sum by (envoy_cluster_name) (increase(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name=~"rest|auth|functions|storage|realtime"}[$__range])) > 0', {
          refId: 'TB',
          legendFormat: '{{envoy_cluster_name}} egress',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Bytes between the gateway and each service. Ingress, above the axis, is the requests sent to the service. Egress, below the axis, is the responses it sent back. Both count headers as well as bodies. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        transformations: [
          {
            id: 'renameByRegex',
            options: {
              regex: '^rest(.*)$',
              renamePattern: 'PostgREST$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^auth(.*)$',
              renamePattern: 'Auth$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^functions(.*)$',
              renamePattern: 'Edge Functions$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^storage(.*)$',
              renamePattern: 'Storage$1',
            },
          },
          {
            id: 'renameByRegex',
            options: {
              regex: '^realtime(.*)$',
              renamePattern: 'Realtime$1',
            },
          },
        ],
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
                mode: 'normal',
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
                options: '^PostgREST( .*)?$',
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
                id: 'byRegexp',
                options: '^Auth( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'purple',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Edge Functions( .*)?$',
              },
              properties: [
                {
                  id: 'color',
                  value: {
                    mode: 'fixed',
                    fixedColor: 'orange',
                  },
                },
              ],
            },
            {
              matcher: {
                id: 'byRegexp',
                options: '^Storage( .*)?$',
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
                id: 'byRegexp',
                options: '^Realtime( .*)?$',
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
  ],
)
