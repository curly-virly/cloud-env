# Screenshots and videos in cloud sessions

Learned on Fjällripa (fjallripa#165, #167) and the-hunt. Recipes: `recipes/captures/`.

- **No GPU.** Cloud containers render WebGL in software (~5 fps). Every Playwright action that waits for a rendered frame costs seconds; budget for it.
- **Triggered, not warmed.** Captures run when asked, for the screens a change touches. Don't warm or pre-capture in the background.
- **`--only a,b` on every capture command**, plus `--list` to name the screens. A full run is the exception.
- **Estimate up front, time per shot.** Print the estimate from recorded timings before starting (`shot-times.mjs`), and each shot's time as it finishes; save the times so the next estimate is better.
- **Run hot.** Keep the app server running between captures (`KEEP_APP=1` with `app-hot.sh`) and reuse it; a cold start re-pulls data and rebuilds.
- **Wait on readiness signals, not sleeps.** A server answering, a `data-ready` attribute, a network-idle event. Fixed waits add up.
- **Single frames from a known state.** Put the app in the state directly (URL, seeded storage, a test hook) and capture once; don't tap through the UI to get there. Taps are for walkthroughs that prove a flow.
- **Fresh page per shot** unless measured faster: a shared page was slower on Fjällripa (heavier map state over time).
- **Console and page errors fail the run.** A crash inside a canvas often shows only as a fallback.
- **No interactive browser testing as a requirement.** Acceptance is the capture command passing and the images looked at.
