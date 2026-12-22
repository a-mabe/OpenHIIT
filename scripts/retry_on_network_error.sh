#!/bin/bash
# Runs a command, retrying only when it fails with a download error such as
# Maven Central's HTTP 429. Other failures (e.g. compile errors) fail at once.
#
# Usage: bash scripts/retry_on_network_error.sh flutter build apk --debug
set -o pipefail

# Seconds to wait before each retry.
read -r -a delays <<< "${RETRY_DELAYS:-30 60}"
network_error='downloading artifacts from the network|Too Many Requests|Could not (GET|HEAD) |Received status code (429|5[0-9][0-9])|(Read|Connect|Connection) timed out|Connection reset'

log=$(mktemp)
trap 'rm -f "$log"' EXIT

attempt=0
while true; do
  "$@" 2>&1 | tee "$log"
  status=$?
  [ "$status" -eq 0 ] && exit 0

  if [ "$attempt" -ge "${#delays[@]}" ] || ! grep -qE "$network_error" "$log"; then
    exit "$status"
  fi

  delay=${delays[$attempt]}
  attempt=$((attempt + 1))
  echo "Download error. Retry $attempt of ${#delays[@]} in ${delay}s..."
  sleep "$delay"
done
