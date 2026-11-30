import { expect, test } from "bun:test";
import { serializeExamples, type Example } from "./examples";

test("examples.toml round-trips", () => {
  const examples: Example[] = [
    { input: "examples/1.txt", part1: "142", part2: "", auto: true },
    { text: 'a\\b """ c\n', part1: "", part2: "281", args: { size: 7, name: "x y" } },
  ];
  const parsed = Bun.TOML.parse(serializeExamples(examples)) as { example: Example[] };
  expect(parsed.example).toEqual(examples);
});

test("example text with quotes and backslashes at the edges round-trips (2015 day 8)", () => {
  const texts = ['""', '"abc"', '"aaa\\"aaa"', '"\\x27"', "'quoted'", "it's ''' here\\", '""\n"abc"\n'];
  const examples: Example[] = texts.map((text) => ({ text, part1: "", part2: "" }));
  const parsed = Bun.TOML.parse(serializeExamples(examples)) as { example: Example[] };
  expect(parsed.example.map((e) => e.text)).toEqual(texts);
});
