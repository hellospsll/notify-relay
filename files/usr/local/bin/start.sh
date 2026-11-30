#!/bin/sh
# notify-relay container entrypoint
# 1) render the relay listener config from runtime secrets (never baked into the image)
# 2) keep the listener alive behind the public API front
if [ -z "$SB_UUID" ] || [ -z "$SB_ROUTES" ]; then
  echo "startup: runtime configuration unavailable" >&2
  exit 1
fi

sed -e "s|@@UUID@@|$SB_UUID|g" -e "s|@@ROUTES@@|$SB_ROUTES|g" \
  /etc/sing-box/config.json > /run/relay.json || exit 1

(
  while :; do
    /usr/local/bin/sing-box run -c /run/relay.json >>/dev/null 2>&1
    sleep 3
  done
) &
exec /usr/local/bin/caddy run --config /etc/caddy/Caddyfile
