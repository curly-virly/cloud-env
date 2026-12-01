#!/usr/bin/env bash
# Throwaway local Supabase (CLI v2) for tests and screenshots. Safe to run again: reuses what is running.
# Usage: supabase-local.sh <dir> <project-id>   e.g. .local-supabase sheriffs-local
# Prints API_URL, ANON_KEY and SERVICE_ROLE_KEY as KEY=value lines on stdout; the app applies its own migrations.
# First run pulls ~4 GB of images (minutes). Pinned to v2: v3 writes config.jsonc that the sed below can't edit.
set -euo pipefail
DIR=${1:?dir}; ID=${2:?project-id}
HERE=$(cd "$(dirname "$0")" && pwd)
export SUPABASE_INTERNAL_IMAGE_REGISTRY=${SUPABASE_INTERNAL_IMAGE_REGISTRY:-ghcr.io}
"$HERE/docker.sh" >&2
if [ ! -f "$DIR/supabase/config.toml" ]; then
  mkdir -p "$DIR"
  (cd "$DIR" && bunx supabase@2 init --force >/dev/null)
  sed -i "s/^project_id = .*/project_id = \"$ID\"/; s/^enable_anonymous_sign_ins = false/enable_anonymous_sign_ins = true/" "$DIR/supabase/config.toml"
fi
if ! docker ps --format '{{.Names}}' | grep -qx "supabase_db_$ID"; then
  echo "Starting local Supabase (first run pulls images)…" >&2
  (cd "$DIR" && bunx supabase@2 start -x studio,realtime,edge-runtime,logflare,vector,imgproxy,supavisor,postgres-meta,mailpit >/dev/null)
fi
# On a first start some services restart a few times before they settle, and status prints nothing meanwhile.
for _ in $(seq 30); do
  out=$(cd "$DIR" && bunx supabase@2 status -o env 2>/dev/null | grep -E '^(API_URL|ANON_KEY|SERVICE_ROLE_KEY)=' || true)
  [ "$(printf '%s\n' "$out" | grep -c .)" -ge 3 ] && { printf '%s\n' "$out"; exit 0; }
  sleep 5
done
echo "local Supabase didn't come up (docker ps, /tmp/dockerd.log)" >&2
exit 1
