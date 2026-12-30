FROM halohub/halo:2.28.2
ENV SPRING_SQL_INIT_PLATFORM=postgresql MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE=health \
    LOGGING_LEVEL_ROOT=WARN TZ=UTC
# Railway's edge connects from 100.64.0.0/10 and sets X-Real-IP to the visitor, replacing
# anything the visitor sent. Halo trusts neither by default, so every visitor would share
# one sign-in limit and one comment address. The rest are Halo's own defaults.
ENV HALO_PROXY_TRUSTED_PROXIES=100.64.0.0/10,127.0.0.0/8,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,::1/128,fc00::/7,fe80::/10 \
    HALO_PROXY_CLIENT_IP_HEADER=X-Real-IP
COPY --chmod=755 railway-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
