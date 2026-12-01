# Network hosts per recipe

Add these to the environment's allowlist (`update_environment`, exact hosts only). Package registries are allowed by default.

| Recipe | Hosts |
|---|---|
| `supabase-local` | `ghcr.io` plus whatever Docker registries the Supabase images pull from (check `/tmp/dockerd.log` for a denied host and add it here) |
| `fjallripa` map data | `*.lantmateriet.se`, `geodata.skogsstyrelsen.se`, `overpass-api.de`, `overpass.private.coffee` (list exact hosts when adding) |
