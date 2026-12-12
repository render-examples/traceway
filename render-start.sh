#!/bin/sh
# Fills in settings that Render only knows at runtime, then starts Traceway.
set -e

# Render gives the ClickHouse private service's hostname without a port.
# Traceway talks to ClickHouse over the native protocol on port 9000.
if [ -z "$CLICKHOUSE_SERVER" ] && [ -n "$CLICKHOUSE_HOST" ]; then
  export CLICKHOUSE_SERVER="$CLICKHOUSE_HOST:9000"
fi

# Use the onrender.com URL unless APP_BASE_URL is set (e.g. for a custom domain).
export APP_BASE_URL="${APP_BASE_URL:-$RENDER_EXTERNAL_URL}"

exec /usr/local/bin/traceway "$@"
