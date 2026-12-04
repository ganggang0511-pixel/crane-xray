# Crane Cloud Xray node: VLESS + WebSocket (plain WS inside container;
# platform edge terminates TLS, clients connect with security=tls on 443).
#
# Official ghcr.io/xtls/xray-core image has no shell, so copy the binary
# (and geodata) into Alpine where entrypoint.sh can run.
FROM ghcr.io/xtls/xray-core:latest AS xray-src

FROM alpine:3.20
COPY --from=xray-src /usr/local/bin/xray /usr/local/bin/xray
COPY --from=xray-src /usr/local/share/xray /usr/local/share/xray
COPY --chmod=755 entrypoint.sh /entrypoint.sh

# UUID must be supplied at runtime via environment variable (no default).
ENV PORT=8080 \
    WSPATH=/tk-rail
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
