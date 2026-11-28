// AoC asks people not to redistribute puzzle text or inputs. This repo is public, so the
// guard is structural: if any of these ever become tracked, `bun run check` fails.
import { expect, test } from "bun:test";
import { readFileSync } from "fs";
import { join } from "path";
import { ROOT } from "./store";

const tracked = Bun.spawnSync(["git", "ls-files"], { cwd: ROOT }).stdout.toString().trim().split("\n");

test("no inputs, puzzle pages or example inputs are tracked", () => {
  const leaks = tracked.filter((f) => /(^|\/)(input\.txt|puzzle\.(html|md))$|\/examples\/[^/]+$|(^|\/)example\d*\.txt$/.test(f));
  expect(leaks).toEqual([]);
});

test("examples.toml never carries extracted puzzle text inline", () => {
  const offenders = tracked
    .filter((f) => f.endsWith("examples.toml"))
    .filter((f) => {
      const { example = [] } = Bun.TOML.parse(readFileSync(join(ROOT, f), "utf8")) as { example?: { text?: string; auto?: boolean }[] };
      // inline `text` is only for tests you invent yourself (auto = false)
      return example.some((e) => e.text !== undefined && e.auto !== false);
    });
  expect(offenders).toEqual([]);
});
