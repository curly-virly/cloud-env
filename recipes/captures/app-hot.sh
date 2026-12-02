#!/usr/bin/env bash
# Source this before a capture: starts the app's local server, or reuses one kept running from this checkout ("hot").
# Caller sets: APP_NAME (e.g. fjallripa), APP_CMD (server command, e.g. "npx vite dev --port 8090 --strictPort --host 127.0.0.1"),
#   PORT, optional APP_PREPARE (command run before a cold start only, e.g. a data pull), KEEP_APP=1 to keep it running.
# Exports BASE_URL, APP_HOT (1/0) and APP_START_SECS. Stop a kept app with: app-stop.sh <name> <port>.
# Waits on the server answering, never on a fixed sleep.
set -euo pipefail
: "${APP_NAME:?}" "${APP_CMD:?}" "${PORT:?}"
export BASE_URL=${BASE_URL:-http://127.0.0.1:$PORT}
_T0=$(date +%s)
_KEPT=/tmp/$APP_NAME-app-$PORT # "<pid> <checkout>"
if [ -f "$_KEPT" ] && read -r _KPID _KDIR <"$_KEPT" && [ "$_KDIR" = "$PWD" ] && kill -0 "$_KPID" 2>/dev/null &&
  curl -sf -o /dev/null "$BASE_URL/"; then
  export APP_HOT=1 APP_START_SECS=$(($(date +%s) - _T0))
  echo "Reusing the app kept running on $BASE_URL"
  return 0 2>/dev/null || exit 0
fi
rm -f "$_KEPT"
export APP_HOT=0
[ -n "${APP_PREPARE:-}" ] && eval "$APP_PREPARE"
# Something else on the port would be captured instead of this checkout's code.
if curl -sf -o /dev/null "$BASE_URL/"; then echo "Port $PORT is already serving something; stop it first." >&2; exit 1; fi
# Own process group, so stopping it stops the whole tree.
setsid bash -c "$APP_CMD" >"/tmp/$APP_NAME-app.log" 2>&1 &
_APP=$!
if [ "${KEEP_APP:-}" = 1 ]; then
  echo "$_APP $PWD" >"$_KEPT"
  echo "App kept running after this capture"
else
  trap 'kill -- -$_APP 2>/dev/null || kill $_APP 2>/dev/null' EXIT
fi
for _ in $(seq 120); do curl -sf -o /dev/null "$BASE_URL/" && break; sleep 1; done
curl -sf -o /dev/null "$BASE_URL/" || { echo "App didn't answer on $BASE_URL (/tmp/$APP_NAME-app.log)" >&2; exit 1; }
export APP_START_SECS=$(($(date +%s) - _T0))
