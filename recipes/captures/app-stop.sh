#!/usr/bin/env bash
# Stops an app that app-hot.sh kept running (KEEP_APP=1). Usage: app-stop.sh <name> <port>
N=${1:?name}; P=${2:?port}; K=/tmp/$N-app-$P
if [ -f "$K" ] && read -r PID _ <"$K"; then kill -- -"$PID" 2>/dev/null || kill "$PID" 2>/dev/null; rm -f "$K"; echo "Stopped the kept app"; else echo "No kept app on port $P"; fi
