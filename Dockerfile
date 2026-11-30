FROM alpine:3.22

ARG SINGBOX_VERSION=1.14.6
ARG CADDY_VERSION=2.11.9

RUN apk add --no-cache ca-certificates tzdata wget \
 && wget -qO /tmp/sb.tgz "https://github.com/SagerNet/sing-box/releases/download/v${SINGBOX_VERSION}/sing-box-${SINGBOX_VERSION}-linux-amd64.tar.gz" \
 && mkdir -p /opt/sbx && tar -xzf /tmp/sb.tgz -C /opt/sbx --strip-components=1 \
 && install -m 755 /opt/sbx/sing-box /usr/local/bin/sing-box \
 && wget -qO /tmp/cd.tgz "https://github.com/caddyserver/caddy/releases/download/v${CADDY_VERSION}/caddy_${CADDY_VERSION}_linux_amd64.tar.gz" \
 && mkdir -p /opt/cd && tar -xzf /tmp/cd.tgz -C /opt/cd caddy \
 && install -m 755 /opt/cd/caddy /usr/local/bin/caddy \
 && rm -rf /tmp/sb.tgz /tmp/cd.tgz /opt/sbx /opt/cd

COPY files/ /

RUN chmod 755 /usr/local/bin/start.sh \
 && sing-box version \
 && caddy version

EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/start.sh"]
