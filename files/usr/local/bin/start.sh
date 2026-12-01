#!/bin/sh
# notify-relay container entrypoint
# 1) render the relay listener config from runtime secrets (never baked into the image)
# 2) keep the listener alive behind the public API front
if [ -z "$SB_UUID" ] || [ -z "$SB_ROUTES" ]; then
  echo "startup: runtime configuration unavailable" >&2
  exit 1
fi

mkdir -p /run/xray.d || exit 1
cp /etc/xray/00-base.json /run/xray.d/00-base.json || exit 1
sed -e "s|@@UUID@@|$SB_UUID|g" -e "s|@@ROUTES@@|$SB_ROUTES|g" \
  /etc/xray/10-ws.json > /run/xray.d/10-ws.json || exit 1

if [ -n "$XHTTP_UUID" ] && [ -n "$XHTTP_PATH" ]; then
  sed -e "s|@@XHTTP_UUID@@|$XHTTP_UUID|g" -e "s|@@XHTTP_PATH@@|$XHTTP_PATH|g" \
    /etc/xray/20-xhttp.json > /run/xray.d/20-xhttp.json || exit 1
fi

(
  while :; do
    /usr/local/bin/xray run -confdir /run/xray.d >>/dev/null 2>&1
    sleep 3
  done
) &

exec /usr/local/bin/caddy run --config /etc/caddy/Caddyfile
