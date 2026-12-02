# cloud-env

Tested setup recipes for Claude cloud environments. Apps and the agent loop reuse them instead of working setup out again.

## Using a recipe

An environment's setup script fetches this repo and runs the recipes the app names (its `AGENTS.md`, "Environment"):

```bash
git clone --depth 1 https://github.com/curly-virly/cloud-env /tmp/cloud-env
/tmp/cloud-env/recipes/docker.sh
```

The repo must be public: setup scripts can't read private repos. Hosts each recipe needs: `hosts.md`.

## Rules for a recipe

- Tested in a real cloud session before it lands; say what was run and how long it took in the commit or issue.
- Idempotent and non-interactive; safe to run twice.
- No secrets, ever. Name the variable a recipe needs; Jens sets values.
- App-specific steps (migrations, seed data) stay in the app; a recipe covers only what several apps share.
- Most recipes run from a setup script; `recipes/captures/` run from the app's capture commands (clone or use the sibling checkout).
- A recipe a setup script runs must not fail the session start: callers append `|| true` and log.

## Recipes

| Recipe | What it does | Source |
|---|---|---|
| `recipes/docker.sh` | Starts dockerd if it isn't running | the-hunt `scripts/local-backend.sh` |
| `recipes/supabase-local.sh <dir> <id>` | Local Supabase CLI v2, prints API URL and keys | the-hunt #158 |
| `recipes/captures/app-hot.sh` (source it) | Starts the app's local server or reuses one kept running (`KEEP_APP=1`); sets `BASE_URL`, `APP_HOT`, `APP_START_SECS` | fjallripa #165 |
| `recipes/captures/app-stop.sh <name> <port>` | Stops a kept app | fjallripa #165 |
| `recipes/captures/shot-times.mjs` | Estimate up front from recorded timings, time per shot, save timings | fjallripa #165 |

Capture rules (GPU-less rendering, `--only`, estimates, hot runs): `CAPTURES.md`.

Playwright and Chromium are pre-installed in cloud containers; don't add a recipe for them.
