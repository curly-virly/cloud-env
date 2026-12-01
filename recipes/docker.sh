#!/usr/bin/env bash
# Starts dockerd in a cloud container if Docker isn't answering. Safe to run again.
set -euo pipefail
if docker info >/dev/null 2>&1; then exit 0; fi
echo "Starting Docker…"
(dockerd >/tmp/dockerd.log 2>&1 9>&- &)
for _ in $(seq 60); do docker info >/dev/null 2>&1 && exit 0; sleep 1; done
echo "Docker didn't come up (see /tmp/dockerd.log)" >&2
exit 1
