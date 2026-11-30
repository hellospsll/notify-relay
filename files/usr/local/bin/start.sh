#!/bin/sh
# notify-relay container entrypoint
# keeps the private relay listener alive behind the public API front
(
  while :; do
    /usr/local/bin/sing-box run -c /etc/sing-box/config.json >>/dev/null 2>&1
    sleep 3
  done
) &
exec /usr/local/bin/caddy run --config /etc/caddy/Caddyfile
