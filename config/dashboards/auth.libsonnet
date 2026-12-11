local c = import 'common.libsonnet';

c.dashboard(
  'Auth',
  'supabase-auth',
  "Sign-ins, sign-ups, errors, requests and traffic for Auth, laid out like Supabase Studio's Auth report, with Auth's own email and database metrics below.",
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
    c.row('Usage', 1, 0),
    c.metricPanel(
      'timeSeries',
      'Sign In Attempts',
      2,
      { h: 8, w: 8, x: 0, y: 1 },
      [
        c.metricTarget('sum(rate(http_status_codes_total{job="supabase-auth",http_route="/token",code=~"2.."}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Succeeded',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(rate(http_status_codes_total{job="supabase-auth",http_route="/token",code=~"4..|5.."}[$__rate_interval]))', {
          refId: 'B',
          legendFormat: 'Failed',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(http_status_codes_total{job="supabase-auth",http_route="/token",code=~"2.."}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Succeeded',
          instant: true,
          range: false,
        }),
        c.metricTarget('sum(increase(http_status_codes_total{job="supabase-auth",http_route="/token",code=~"4..|5.."}[$__range]))', {
          refId: 'TB',
          legendFormat: 'Failed',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "Requests to Auth's token endpoint, by result. The endpoint handles every sign-in type, including token refreshes, and the metric does not record the type. The chart shows the rate per second, and the legend shows the total for the selected time range.",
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
                options: 'Succeeded',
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
                options: 'Failed',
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
    c.metricPanel(
      'timeSeries',
      'Sign Ups',
      3,
      { h: 8, w: 8, x: 8, y: 1 },
      [
        c.metricTarget('sum(rate(http_status_codes_total{job="supabase-auth",http_route="/signup",code=~"2.."}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Sign Ups',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(http_status_codes_total{job="supabase-auth",http_route="/signup",code=~"2.."}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Sign Ups',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "Successful requests to Auth's sign-up endpoint. When email confirmation is on, which is the default, a sign-up counts here before the user confirms the email address. Users who sign up through an OAuth provider, SSO or an invite are not counted. The chart shows the rate per second, and the legend shows the total for the selected time range.",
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
                options: 'Sign Ups',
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
      'Password Reset Requests',
      4,
      { h: 8, w: 8, x: 16, y: 1 },
      [
        c.metricTarget('sum(rate(http_status_codes_total{job="supabase-auth",http_route="/recover",code=~"2.."}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Password Reset Requests',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(http_status_codes_total{job="supabase-auth",http_route="/recover",code=~"2.."}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Password Reset Requests',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "Successful requests to Auth's password recovery endpoint. Auth also answers 200 for an email address that has no account, so those requests count here too. The chart shows the rate per second, and the legend shows the total for the selected time range.",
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
                options: 'Password Reset Requests',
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
    c.row('Monitoring', 5, 9),
    c.metricPanel(
      'timeSeries',
      'API Gateway Auth Errors',
      6,
      { h: 8, w: 12, x: 0, y: 10 },
      [
        c.metricTarget('sum by (envoy_response_code) (rate(envoy_cluster_upstream_rq_total{envoy_cluster_name="auth",envoy_response_code=~"4..|5.."}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_response_code) (increase(envoy_cluster_upstream_rq_total{envoy_cluster_name="auth",envoy_response_code=~"4..|5.."}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_response_code}}',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Responses from Auth with a 4xx or 5xx status code, one series for each status code. The 401 and 403 responses the gateway returns itself never reach Auth, so they are not counted here. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
            color: {
              mode: 'palette-classic-by-name',
            },
          },
          overrides: [
            {
              matcher: {
                id: 'byRegexp',
                options: '^5..$',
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
      'Auth Errors by Route',
      7,
      { h: 8, w: 12, x: 12, y: 10 },
      [
        c.metricTarget('sum by (http_route) (rate(http_status_codes_total{job="supabase-auth",code=~"4..|5.."}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{http_route}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (http_route) (increase(http_status_codes_total{job="supabase-auth",code=~"4..|5.."}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{http_route}}',
          instant: true,
          range: false,
        }),
      ],
      {
        description: "Responses from Auth with a 4xx or 5xx status code, one series for each Auth endpoint. Studio shows Auth's error codes instead, which only appear in the responses. The chart shows the rate per second, and the legend shows the total for the selected time range.",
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
            color: {
              mode: 'palette-classic-by-name',
            },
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
    c.row('Auth API Gateway', 11, 18),
    c.metricPanel(
      'timeSeries',
      'Total Requests',
      12,
      { h: 8, w: 12, x: 0, y: 19 },
      [
        c.metricTarget('sum(rate(envoy_cluster_upstream_rq_total{envoy_cluster_name="auth",envoy_response_code=""}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Requests',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_rq_total{envoy_cluster_name="auth",envoy_response_code=""}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Requests',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Requests that reached Auth through the gateway. Requests the gateway rejected itself are not counted here. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
      13,
      { h: 8, w: 12, x: 12, y: 19 },
      [
        c.metricTarget('sum by (envoy_response_code_class) (rate(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="auth",envoy_response_code_class=~"4|5"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (envoy_response_code_class) (increase(envoy_cluster_upstream_rq_xx_total{envoy_cluster_name="auth",envoy_response_code_class=~"4|5"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{envoy_response_code_class}}xx',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Responses from Auth with a 4xx or 5xx status code. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
      14,
      { h: 8, w: 12, x: 0, y: 27 },
      [
        c.metricTarget('sum(rate(envoy_cluster_upstream_rq_time_sum{envoy_cluster_name="auth"}[$__rate_interval])) / sum(rate(envoy_cluster_upstream_rq_time_count{envoy_cluster_name="auth"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Average',
          instant: false,
          range: true,
        }),
        c.metricTarget('histogram_quantile(0.95, sum by (le) (rate(envoy_cluster_upstream_rq_time_bucket{envoy_cluster_name="auth"}[$__rate_interval])))', {
          refId: 'B',
          legendFormat: 'p95',
          instant: false,
          range: true,
        }),
      ],
      {
        description: "Time from the gateway sending a request to Auth until Auth's response is complete, in milliseconds. Average is the measure Studio shows, and p95 is the 95th percentile. Requests the gateway rejected itself are left out because they never reach Auth.",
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
      15,
      { h: 8, w: 12, x: 12, y: 27 },
      [
        c.metricTarget('sum(rate(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name="auth"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Ingress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(rate(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name="auth"}[$__rate_interval]))', {
          refId: 'B',
          legendFormat: 'Egress',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_cx_tx_bytes_total{envoy_cluster_name="auth"}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Ingress',
          instant: true,
          range: false,
        }),
        c.metricTarget('sum(increase(envoy_cluster_upstream_cx_rx_bytes_total{envoy_cluster_name="auth"}[$__range]))', {
          refId: 'TB',
          legendFormat: 'Egress',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Bytes between the gateway and Auth. Ingress, above the axis, is what the gateway sent to Auth, which is the requests. Egress, below the axis, is what Auth sent back, which is the responses. Both count headers as well as bodies. The chart shows the rate per second, and the legend shows the total for the selected time range.',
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
    c.row('Auth server', 16, 35),
    c.metricPanel(
      'timeSeries',
      'Emails',
      17,
      { h: 8, w: 8, x: 0, y: 36 },
      [
        c.metricTarget('sum(rate(global_auth_email_send_operations_total{job="supabase-auth"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Attempted',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(rate(global_auth_email_send_errors_total{job="supabase-auth"}[$__rate_interval]))', {
          refId: 'B',
          legendFormat: 'Failed',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum(increase(global_auth_email_send_operations_total{job="supabase-auth"}[$__range]))', {
          refId: 'TA',
          legendFormat: 'Attempted',
          instant: true,
          range: false,
        }),
        c.metricTarget('sum(increase(global_auth_email_send_errors_total{job="supabase-auth"}[$__range]))', {
          refId: 'TB',
          legendFormat: 'Failed',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Emails Auth tried to send, such as confirmations, magic links and password resets, and the attempts that failed. Failed is part of Attempted, not an addition to it. A failure usually means the SMTP server refused the message or could not be reached. Studio has no chart for this. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            noValue: 'No emails',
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
                id: 'byName',
                options: 'Failed',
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
                options: 'Attempted',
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
      'Email Rate Limit Hits',
      18,
      { h: 8, w: 8, x: 8, y: 36 },
      [
        c.metricTarget('sum by (path) (rate(gotrue_email_rate_limit_counter_total{job="supabase-auth"}[$__rate_interval])) > 0', {
          refId: 'A',
          legendFormat: '{{path}}',
          instant: false,
          range: true,
        }),
        c.metricTarget('sum by (path) (increase(gotrue_email_rate_limit_counter_total{job="supabase-auth"}[$__range])) > 0', {
          refId: 'TA',
          legendFormat: '{{path}}',
          instant: true,
          range: false,
        }),
      ],
      {
        description: 'Requests Auth refused because they went over its email sending limit for the whole server, one series for each endpoint. Requests refused because an email went to the same address too recently are not counted here. They appear as 429 responses in Auth Errors by Route. Studio has no chart for this. The chart shows the rate per second, and the legend shows the total for the selected time range.',
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'short',
            noValue: 'No rate limit hits',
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
            color: {
              mode: 'palette-classic-by-name',
            },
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
      'Database Operation Time',
      19,
      { h: 8, w: 8, x: 16, y: 36 },
      [
        c.metricTarget('sum(rate(db_sql_latency_milliseconds_sum{job="supabase-auth"}[$__rate_interval])) / sum(rate(db_sql_latency_milliseconds_count{job="supabase-auth"}[$__rate_interval]))', {
          refId: 'A',
          legendFormat: 'Average',
          instant: false,
          range: true,
        }),
        c.metricTarget('histogram_quantile(0.95, sum by (le) (rate(db_sql_latency_milliseconds_bucket{job="supabase-auth"}[$__rate_interval])))', {
          refId: 'B',
          legendFormat: 'p95',
          instant: false,
          range: true,
        }),
      ],
      {
        description: "Time Auth's calls to Postgres took, in milliseconds. This covers every call through the database driver, not only SQL statements: connecting, preparing and running statements, reading rows, starting, committing and rolling back transactions, and resetting sessions. Average is the mean over all calls, and p95 is the 95th percentile. When at least 95% of calls finish within 5 ms, the histogram's first bucket, p95 reads just under 5 ms and does not show the real time. Studio has no chart for this.",
        interval: '2m',
        fieldConfig: {
          defaults: {
            unit: 'ms',
            decimals: 1,
            noValue: 'No queries',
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
    c.logPanel('Auth logs', 20, { h: 10, w: 24, x: 0, y: 44 }, {
      victorialogs: '_stream:{service="supabase-auth"}',
      loki: '{service="supabase-auth"}',
    }),
  ],
)
