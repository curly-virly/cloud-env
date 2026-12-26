# Notes for coding agents

Shared, tested setup recipes for cloud environments. `README.md` has the rules for a recipe; `CAPTURES.md` the capture rules.

## Agent loop

This repo is in the agent loop (`curly-virly/agent-loop`: `SPEC.md`, prompts, `repos.md`; kind and mode in `repos.md`,
since 2026-12-02). Agents build, check and merge what that mode allows (`SPEC.md`, What may start); the rules there apply here, and this section
adds what is specific to this repo. New issues for the loop use the **Intent** template.

- **Requests**: when Jens asks for something to be built, follow agent-loop `prompts/planner.md`: intent issues, then
  suggest the loop (`ready`). If he asks for a direct session anyway, say first that it bypasses the loop.
- **Checks**: `bash -n` on every changed `*.sh`; a changed recipe is run once in the builder's cloud session and the PR says
  what ran and how long it took (README, Rules for a recipe).
- **Evaluator command**: none. The evaluator reads the diff against each criterion and cites the file and line.
- **High-risk paths** (always wait for `merge-ok`): `recipes/` (setup scripts run them as root in every session start),
  `hosts.md`.
- **Not for the loop**: changing an environment's settings or setup script (Jens approves those), secret values.
