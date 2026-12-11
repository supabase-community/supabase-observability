local selectBackend(name, supported) =
  local value = std.extVar(name);
  assert std.objectHas(supported, value) :
         'Unsupported %s=%s. Supported values: %s' % [name, value, std.join(', ', std.objectFields(supported))];
  supported[value];

local logsBackend = selectBackend('BACKEND_LOGS', {
  victorialogs: {
    datasource: { type: 'victoriametrics-logs-datasource', uid: 'victorialogs' },
    queryType: 'instant',
  },
  loki: {
    datasource: { type: 'loki', uid: 'loki' },
    queryType: 'range',
  },
});

{
  logs: {
    datasource: logsBackend.datasource,
    target(queries): {
      datasource: logsBackend.datasource,
      editorMode: 'code',
      expr: selectBackend('BACKEND_LOGS', queries),
      maxLines: 100,
      queryType: logsBackend.queryType,
      refId: 'A',
    },
  },
  metrics: selectBackend('BACKEND_METRICS', {
    victoriametrics: {
      local datasource = { type: 'prometheus', uid: 'prometheus' },
      datasource: datasource,
      target(expr, options): options { datasource: datasource, expr: expr },
    },
  }),
}
