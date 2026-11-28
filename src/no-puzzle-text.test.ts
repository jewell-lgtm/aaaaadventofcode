// AoC asks people not to redistribute puzzle text or inputs. This repo is public, so the
// guard is structural: if any of these ever become tracked, `bun run check` fails.
import { expect, test } from "bun:test";
import { ROOT } from "./store";

const tracked = Bun.spawnSync(["git", "ls-files"], { cwd: ROOT }).stdout.toString().trim().split("\n");

test("no inputs, puzzle pages or example inputs are tracked", () => {
  const leaks = tracked.filter((f) => /(^|\/)(input\.txt|puzzle\.(html|md))$|\/examples\/[^/]+$|(^|\/)example\d*\.txt$/.test(f));
  expect(leaks).toEqual([]);
});

test("examples.toml (example inputs inline = puzzle text) is never tracked", () => {
  expect(tracked.filter((f) => f.endsWith("examples.toml"))).toEqual([]);
});
