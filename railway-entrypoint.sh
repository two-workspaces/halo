#!/bin/bash
set -u
port=${PORT:-8090}
child=
stop() {
  if [[ -n $child ]]; then
    kill -TERM "$child" 2>/dev/null || true
    wait "$child" || true
    child=
  fi
}
trap 'stop; exit 0' TERM INT
notice() {
  stop
  echo "Halo setup: $1" >&2
  local root
  root=$(mktemp -d)
  mkdir -p "$root/actuator/health"
  printf '<!doctype html><meta charset="utf-8"><title>Halo setup</title><main style="font:18px system-ui;margin:10%% auto;max-width:36em"><h1>Halo setup</h1><p>%s</p><p>Check your Railway settings and deploy logs, then redeploy.</p></main>' "$1" > "$root/index.html"
  cp "$root/index.html" "$root/actuator/health/readiness"
  exec jwebserver -b 0.0.0.0 -p "$port" -d "$root" -o none
}
limit=$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo max)
if [[ $limit =~ ^[0-9]+$ ]] && (( limit < 900000000 )); then
  notice 'Halo needs more memory. Set the Halo service to at least 1 GB.'
fi
[[ ${HALO_EXTERNAL_URL:-} =~ ^https://[a-zA-Z0-9.-]+$ ]] || notice 'Set HALO_EXTERNAL_URL to https:// followed by your hostname without a trailing slash.'
[[ ${SPRING_R2DBC_URL:-} == r2dbc:pool:postgresql://* && -n ${SPRING_R2DBC_USERNAME:-} && -n ${SPRING_R2DBC_PASSWORD:-} ]] || notice 'Restore the Postgres connection variables.'
# Limit native threads and leave room for class metadata, network buffers and plugins.
start() {
  java -XX:ActiveProcessorCount=2 -XX:+UseSerialGC -Xms96m -Xmx384m -XX:MaxDirectMemorySize=96m \
    -XX:SharedArchiveFile=application.jsa -jar application.jar --server.address="$1" --server.port="$2" &
  child=$!
}
# Check the actual database on every start. A marker on the uploads volume
# would leave setup publicly claimable if only Postgres was replaced.
setup=http://127.0.0.1:18090/system/setup
check() {
  curl -s --max-time 8 -H 'Accept: text/html' -o /dev/null -w '%{http_code}:%{redirect_url}' "$setup"
}
for attempt in 1 2 3; do
  start 127.0.0.1 18090
  for i in {1..120}; do
    kill -0 "$child" 2>/dev/null || break
    result=$(check)
    [[ $result == 200:* || $result == 302:*/console ]] && break 2
    sleep 1
  done
  stop
  sleep 4
done
if [[ ${result:-} == 200:* ]]; then
  ADMIN_PASSWORD=${ADMIN_PASSWORD:-}
  [[ ${#ADMIN_PASSWORD} -ge 12 && ${#ADMIN_PASSWORD} -le 72 ]] || notice 'Set ADMIN_PASSWORD to 12–72 characters before setup.'
  printf %s "$ADMIN_PASSWORD" | curl -sS --max-time 120 -o /dev/null -H 'Accept: text/html' \
    --data-urlencode 'password@-' --data-urlencode 'username=admin' --data-urlencode 'language=en' \
    --data-urlencode "siteTitle=${SITE_TITLE:-My site}" --data-urlencode "externalUrl=$HALO_EXTERNAL_URL" "$setup"
  result=$(check)
  # Allow the initial theme and plugin reconcilers to finish writing to the volume.
  sleep 12
fi
[[ ${result:-} == 302:*/console ]] || notice 'Private setup failed. Check Postgres, SITE_TITLE and ADMIN_PASSWORD. Use letters and numbers for the initial password.'
sleep 3
stop
echo 'Halo setup closed. Starting the site.'
start 0.0.0.0 "$port"
wait "$child"
child=
notice 'Halo stopped. Check database connectivity and memory.'
