local backends = import 'backends.libsonnet';
local g = import 'github.com/grafana/grafonnet/gen/grafonnet-v11.4.0/main.libsonnet';

{
  dashboard(title, uid, description, links, panels):
    g.dashboard.new(title)
    + g.dashboard.withUid(uid)
    + g.dashboard.withDescription(description)
    + g.dashboard.withLinks(links)
    + g.dashboard.withPanels(panels, setPanelIDs=false)
    + g.dashboard.withEditable(false)
    + g.dashboard.withSchemaVersion(41)
    + g.dashboard.withTags(['supabase'])
    + g.dashboard.withRefresh('1m')
    + g.dashboard.withTimezone('browser')
    + {
      annotations: { list: [] },
      graphTooltip: 1,
      templating: { list: [] },
      time: { from: 'now-1h', to: 'now' },
      timepicker: { refresh_intervals: ['1m', '5m', '15m'] },
    },

  row(title, id, y): g.panel.row.new(title) + {
    id: id,
    gridPos: { h: 1, w: 24, x: 0, y: y },
    collapsed: false,
    panels: [],
  },

  metricTarget(expr, options): backends.metrics.target(expr, options),

  metricPanel(kind, title, id, grid, targets, options):
    // Let Grafana use its own panel plugin version.
    std.objectRemoveKey(g.panel[kind].new(title), 'pluginVersion') + options + {
      id: id,
      gridPos: grid,
      datasource: backends.metrics.datasource,
      targets: targets,
    },

  logPanel(title, id, grid, queries): std.objectRemoveKey(g.panel.logs.new(title), 'pluginVersion') + {
    id: id,
    gridPos: grid,
    datasource: backends.logs.datasource,
    targets: [backends.logs.target(queries)],
    options: { showTime: true, sortOrder: 'Descending' },
  },
}
