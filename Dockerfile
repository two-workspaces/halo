FROM halohub/halo:2.27.4
ENV SPRING_SQL_INIT_PLATFORM=postgresql MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE=health \
    LOGGING_LEVEL_ROOT=WARN TZ=UTC
COPY --chmod=755 railway-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
