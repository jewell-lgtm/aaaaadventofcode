import { describe, expect, test } from "bun:test";
import { readFileSync } from "fs";
import { join } from "path";
import { acceptedAnswers, extractExamples, title, toMarkdown } from "./puzzle";
import { exampleHash, mergeExamples } from "./sync";

const fixture = (n: string) => readFileSync(join(import.meta.dir, "fixtures", n), "utf8");

describe("block examples", () => {
  const html = fixture("block.html");
  test("title, answers", () => {
    expect(title(html)).toBe("Synthetic Sums");
    expect(acceptedAnswers(html)).toEqual(["4242", "99<1"]);
  });
  test("part 2 answer attaches to the reused example", () => {
    expect(extractExamples(html)).toEqual([{ text: "1 2\n3 4\n", part1: "10", part2: "24", confident: true, constantsDiffer: true }]);
  });
  test("markdown", () => {
    const md = toMarkdown(html, 2099, 9);
    expect(md).toContain("## Day 9: Synthetic Sums");
    expect(md).toContain("```\n1 2\n3 4\n```");
    expect(md).toContain("**`10`**");
    expect(md).toContain("> Part 2 answer: `99<1`");
    expect(md).toContain("Arrows: left (`<`) and right (`>`) both count, and `a<b` means less.");
  });
});

describe("list examples", () => {
  test("multiple inputs share one answer; part 2 adds new examples", () => {
    const ex = extractExamples(fixture("list.html")).map(({ text, part1, part2 }) => ({ text, part1, part2 }));
    expect(ex).toEqual([
      { text: "abba", part1: "0", part2: undefined },
      { text: "baab", part1: "0", part2: undefined },
      { text: "bbb", part1: "-3", part2: undefined },
      { text: "b", part1: undefined, part2: "1" },
      { text: "ababb", part1: undefined, part2: "5" },
      { text: "qqzrq", part1: undefined, part2: undefined }, // `qq` is a quote from the input, not an answer
    ]);
  });
});

describe("mergeExamples", () => {
  const read = (e: { text?: string; input?: string }) => e.text ?? `file:${e.input}`;
  test("keeps your edits, fills blanks, appends new examples inline", () => {
    const existing = [{ text: "abc", part1: "7", part2: "", auto: false }];
    const found = [
      { text: "abc", part1: "1", part2: "2", confident: true, constantsDiffer: false },
      { text: "x\ny", part1: "3", confident: true, constantsDiffer: false },
    ];
    const { examples, added } = mergeExamples(existing, found, read);
    expect(added).toBe(1);
    expect(examples).toEqual([
      { text: "abc", part1: "7", part2: "2", auto: false },
      { text: "x\ny", part1: "3", part2: "", auto: true },
    ]);
  });
});

describe("mergeExamples: deleted examples stay deleted", () => {
  test("a seen example missing from examples.toml isn't re-added", () => {
    const read = (e: { text?: string }) => e.text;
    const found = [
      { text: "old", part1: "1", confident: true, constantsDiffer: false },
      { text: "new", part2: "2", confident: true, constantsDiffer: false },
    ];
    const { examples, added } = mergeExamples([], found, read, new Set([exampleHash("old")]));
    expect(added).toBe(1);
    expect(examples.map((e) => e.text)).toEqual(["new"]);
  });
});

describe("part 2 reusing the part 1 example", () => {
  test("intermediate-state blocks aren't new examples", () => {
    const ex = extractExamples(fixture("reuse.html")).map(({ text, part1, part2 }) => ({ text, part1, part2 }));
    expect(ex).toEqual([{ text: "{P} {Q}\nswap 1 with 2\n", part1: "QP", part2: "PQ" }]);
  });
});
