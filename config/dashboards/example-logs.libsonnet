local backends = import 'backends.libsonnet';
local c = import 'common.libsonnet';

c.dashboard(
  'Example Logs',
  'example-logs',
  'Recent logs from the Supabase Edge Runtime.',
  [],
  [
    c.logPanel('Edge Runtime logs (%s)' % backends.logs.datasource.uid, 1, { h: 16, w: 24, x: 0, y: 0 }, {
      victorialogs: '_stream:{service="supabase-edge-functions"}',
      loki: '{service="supabase-edge-functions"}',
    }),
  ],
)
