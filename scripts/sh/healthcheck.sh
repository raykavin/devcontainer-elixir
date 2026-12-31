#!/bin/sh
# Health check of the production image (Dockerfile). With HEALTHCHECK_URL set it
# requests that URL; otherwise it asks the running node for its process ID, which
# also works for workers and services without an HTTP endpoint.
if [ -n "${HEALTHCHECK_URL:-}" ]; then
  exec curl -fsS -o /dev/null --max-time 5 "$HEALTHCHECK_URL"
fi
exec /app/bin/app pid > /dev/null
