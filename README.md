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
- A recipe a setup script runs must not fail the session start: callers append `|| true` and log.

## Recipes

| Recipe | What it does | Source |
|---|---|---|
| `recipes/docker.sh` | Starts dockerd if it isn't running | the-hunt `scripts/local-backend.sh` |
| `recipes/supabase-local.sh <dir> <id>` | Local Supabase CLI v2, prints API URL and keys | the-hunt #158 |

Playwright and Chromium are pre-installed in cloud containers; don't add a recipe for them.
