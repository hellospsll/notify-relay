FROM alpine:3.22

ARG SINGBOX_VERSION=1.14.6
ARG CADDY_VERSION=2.11.9
ARG XRAY_VERSION=26.11.9

RUN set -eux; \
    apk add --no-cache ca-certificates tzdata curl; \
    curl -fsSL -o /tmp/sb.tgz "https://github.com/SagerNet/sing-box/releases/download/v${SINGBOX_VERSION}/sing-box-${SINGBOX_VERSION}-linux-amd64-musl.tar.gz"; \
    tar -xzf /tmp/sb.tgz -C /tmp; \
    mv /tmp/sing-box-${SINGBOX_VERSION}-linux-amd64-musl/sing-box /usr/local/bin/sing-box; \
    chmod 755 /usr/local/bin/sing-box; \
    curl -fsSL -o /tmp/cd.tgz "https://github.com/caddyserver/caddy/releases/download/v${CADDY_VERSION}/caddy_${CADDY_VERSION}_linux_amd64.tar.gz"; \
    tar -xzf /tmp/cd.tgz -C /tmp caddy; \
    mv /tmp/caddy /usr/local/bin/caddy; \
    chmod 755 /usr/local/bin/caddy; \
    curl -fsSL -o /tmp/xray.zip "https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-64.zip"; \
    unzip -p /tmp/xray.zip xray > /usr/local/bin/xray; \
    chmod 755 /usr/local/bin/xray; \
    rm -rf /tmp/sb.tgz /tmp/cd.tgz /tmp/xray.zip /tmp/sing-box-${SINGBOX_VERSION}-linux-amd64-musl; \
    ls -l /usr/local/bin; \
    /usr/local/bin/sing-box version; \
    /usr/local/bin/caddy version; \
    /usr/local/bin/xray version

COPY files/ /

RUN set -eux; \
    chmod 755 /usr/local/bin/start.sh; \
    ls -l /usr/local/bin /etc/caddy /etc/sing-box

EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/start.sh"]
