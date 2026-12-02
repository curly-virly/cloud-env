// Recorded capture timings, so a trigger prints an estimate up front and the time per shot.
// seed: committed baseline (a full run in a cloud session); local: this machine's latest (git-ignored), wins.
// Format: { start: { cold, hot }, shots: { name: seconds } }. Plain ESM, no dependencies.
import { existsSync, readFileSync, writeFileSync } from "node:fs";

const read = (f) => {
  try { return existsSync(f) ? JSON.parse(readFileSync(f, "utf8")) : {}; } catch { return {}; }
};
export const fmt = (s) => (s < 60 ? `${s} s` : `${Math.floor(s / 60)} m ${s % 60} s`);

export function shotTimes({ seed, local, app, port }) {
  const load = () => {
    const a = read(seed), b = read(local);
    return { start: { ...a.start, ...b.start }, shots: { ...a.shots, ...b.shots } };
  };
  /** Whether app-hot.sh will reuse an app kept running from this checkout. */
  const isHot = () => {
    try {
      const [pid, dir] = readFileSync(`/tmp/${app}-app-${port}`, "utf8").trim().split(" ");
      if (dir !== process.cwd()) return false;
      process.kill(Number(pid), 0);
      return true;
    } catch { return false; }
  };
  /** "Estimate: …"; a screen with no record counts as the median of the recorded ones. */
  const estimate = (names, hot = isHot()) => {
    const t = load();
    const known = Object.values(t.shots).sort((x, y) => x - y);
    const median = known.length ? known[Math.floor(known.length / 2)] : 30;
    const per = names.map((n) => [n, t.shots[n] ?? median]);
    const shots = per.reduce((s, [, v]) => s + v, 0);
    const start = (hot ? t.start.hot : t.start.cold) ?? (hot ? 5 : 60);
    const detail = per.length <= 8 ? ` (${per.map(([n, v]) => `${n} ${v} s`).join(", ")})` : "";
    return `Estimate: ${names.length} screen(s) ≈ ${fmt(shots)}${detail}, plus app start ≈ ${fmt(start)} ` +
      `(${hot ? "hot" : "cold"}); total ≈ ${fmt(shots + start)}`;
  };
  /** Merge this run's per-shot seconds (and app start) into the local file. */
  const save = (shots, start) => {
    const b = read(local);
    const next = { start: { ...b.start }, shots: { ...b.shots, ...shots } };
    if (start) next.start[start.hot ? "hot" : "cold"] = start.secs;
    try { writeFileSync(local, JSON.stringify(next, null, 2) + "\n"); } catch { /* no folder: not recorded */ }
  };
  /** Time one shot and print it: `await timed(name, () => capture())`. */
  const done = {};
  const timed = async (name, fn) => {
    const t0 = Date.now();
    try { return await fn(); } finally {
      done[name] = Math.round((Date.now() - t0) / 1000);
      console.log(`  ${name}: ${fmt(done[name])}`);
    }
  };
  return { load, isHot, estimate, save, timed, done };
}
